'use strict';
/**
 * Dynamic Portfolio Loader (Supabase)
 * Table: projects (id, title, description, image_url, project_url, created_at, user_id, link_type, stack, category)
 * Loads projects into Portfolio section with filtering and modal
 */
(function(){
  const SUPABASE_URL = 'https://kijaowsmujylkrowveqs.supabase.co';
  const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtpamFvd3NtdWp5bGtyb3d2ZXFzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4NzM1MjgsImV4cCI6MjA3OTQ0OTUyOH0.Ih-ch6pFRksr1VIotWp_iIDHZ8xJYCGYNOEDja81XdI';

  if (!window.supabase || !window.supabase.createClient) {
    console.error('Supabase library not loaded before portfolio.js');
    return;
  }

  const client = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
  let cachedProjects = [];

  async function loadPortfolioProjects(){
    const listEl = document.getElementById('portfolio-list');
    const loadingEl = document.getElementById('portfolio-loading');
    if(!listEl){ return; }

    try {
      const { data, error } = await client
        .from('projects')
        .select('id,title,description,image_url,project_url,created_at,link_type,stack,category')
        .order('created_at', { ascending: false });

      if (error) { throw error; }

      if (!data || data.length === 0) {
        if (loadingEl) { loadingEl.textContent = 'No portfolio projects found.'; }
        return;
      }

      if (loadingEl) { loadingEl.remove(); }
      cachedProjects = data;

      data.forEach((row, idx) => {
        const li = document.createElement('li');
        li.className = 'project-item active';
        li.dataset.filterItem = '';
        li.dataset.category = (row.category || 'web development').toLowerCase();
        li.dataset.projectIndex = idx;
        
        const imgSrc = row.image_url || './assets/images/project-1.jpg';
        const linkIcon = getIconForLinkType(row.link_type);
        
        li.innerHTML = `
          <a href="#" onclick="return false;">
            <figure class="project-img">
              <div class="project-item-icon-box">
                <ion-icon name="eye-outline"></ion-icon>
              </div>
              <img src="${imgSrc}" alt="${escapeHtml(row.title)}" loading="lazy" onerror="this.src='./assets/images/project-1.jpg'">
            </figure>
            <h3 class="project-title">${escapeHtml(row.title)}</h3>
            <p class="project-category">${escapeHtml(row.category || 'Web development')}</p>
          </a>`;
        
        li.addEventListener('click', () => openPortfolioModal(idx));
        listEl.appendChild(li);
      });
    } catch(err){
      console.error('Failed to load portfolio:', err);
      if (loadingEl) { loadingEl.textContent = 'Failed to load portfolio.'; }
    }
  }

  function escapeHtml(str){
    return (str || '').replace(/[&<>"']/g, function(m){
      return ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;','\'':'&#39;'}[m]);
    });
  }

  function normalizeUrl(url){
    if (!url) return '#';
    url = url.trim();
    // If URL already has protocol, return as-is
    if (/^https?:\/\//i.test(url)) return url;
    // Add https:// prefix if missing
    return 'https://' + url;
  }

  function normalizeStack(stack){
    if (!stack) return [];
    if (Array.isArray(stack)) return stack;
    if (typeof stack === 'string') {
      try { const parsed = JSON.parse(stack); if (Array.isArray(parsed)) return parsed; } catch(_){ /* ignore */ }
      return stack.split(',').map(s => s.trim()).filter(Boolean);
    }
    return [];
  }

  function getIconForLinkType(linkType){
    const type = (linkType || 'Website').toLowerCase();
    if (type.includes('github')) return 'logo-github';
    if (type.includes('gitlab')) return 'git-branch-outline';
    if (type.includes('bitbucket')) return 'git-network-outline';
    if (type.includes('video')) return 'play-circle-outline';
    if (type.includes('figma')) return 'color-palette-outline';
    if (type.includes('docs') || type.includes('doc')) return 'document-text-outline';
    if (type.includes('demo')) return 'rocket-outline';
    return 'globe-outline';
  }

  function openPortfolioModal(index){
    const project = cachedProjects[index];
    if (!project) return;
    
    // Create modal if doesn't exist
    let container = document.querySelector('[data-portfolio-modal-container]');
    if (!container) {
      const modalHTML = `
        <div class="modal-container" data-portfolio-modal-container>
          <div class="overlay" data-portfolio-overlay></div>
          <section class="testimonials-modal">
            <button class="modal-close-btn" data-portfolio-modal-close-btn>
              <ion-icon name="close-outline"></ion-icon>
            </button>
            <div class="modal-img-wrapper">
              <figure class="modal-avatar-box">
                <img src="" alt="Project" width="80" data-portfolio-modal-img>
              </figure>
            </div>
            <div class="modal-content">
              <h4 class="h3 modal-title" data-portfolio-modal-title></h4>
              <time datetime="" data-portfolio-modal-time style="display:block;margin:4px 0 10px;font-size:var(--fs-8);color:var(--light-gray-70);"></time>
              <div data-portfolio-modal-stack style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:12px;"></div>
              <div data-portfolio-modal-text style="font-size:var(--fs-7);color:var(--light-gray);"></div>
              <div style="margin-top:15px;">
                <a href="#" target="_blank" rel="noopener" data-portfolio-modal-link style="display:inline-flex;align-items:center;gap:6px;color:var(--orange-yellow-crayola);font-weight:var(--fw-500);">
                  <ion-icon name="open-outline"></ion-icon><span>Visit Project</span>
                </a>
              </div>
            </div>
          </section>
        </div>`;
      document.querySelector('.portfolio').insertAdjacentHTML('beforeend', modalHTML);
      container = document.querySelector('[data-portfolio-modal-container]');
      
      // Add event listeners
      const closeBtn = container.querySelector('[data-portfolio-modal-close-btn]');
      const overlay = container.querySelector('[data-portfolio-overlay]');
      if (closeBtn) closeBtn.addEventListener('click', closePortfolioModal);
      if (overlay) overlay.addEventListener('click', closePortfolioModal);
    }
    
    const img = container.querySelector('[data-portfolio-modal-img]');
    const titleEl = container.querySelector('[data-portfolio-modal-title]');
    const timeEl = container.querySelector('[data-portfolio-modal-time]');
    const stackEl = container.querySelector('[data-portfolio-modal-stack]');
    const textEl = container.querySelector('[data-portfolio-modal-text]');
    const linkEl = container.querySelector('[data-portfolio-modal-link]');
    const overlay = container.querySelector('[data-portfolio-overlay]');
    
    img.src = project.image_url || './assets/images/project-1.jpg';
    img.alt = project.title || 'Project image';
    titleEl.textContent = project.title || '';
    timeEl.dateTime = project.created_at || '';
    const created = project.created_at ? new Date(project.created_at) : new Date();
    timeEl.textContent = created.toLocaleDateString(undefined,{year:'numeric',month:'short',day:'numeric'});
    
    const stackArr = normalizeStack(project.stack);
    stackEl.innerHTML = stackArr.map(s => 
      `<span style="background:var(--onyx);color:var(--light-gray);padding:4px 10px;border-radius:8px;font-size:11px;">${escapeHtml(s)}</span>`
    ).join('');
    
    textEl.innerHTML = `<p style="line-height:1.5;">${escapeHtml(project.description || '')}</p>`;
    
    const modalLinkIcon = getIconForLinkType(project.link_type);
    linkEl.href = normalizeUrl(project.project_url);
    linkEl.innerHTML = `<ion-icon name="${modalLinkIcon}"></ion-icon><span>Visit ${escapeHtml(project.link_type || 'Project')}</span>`;
    
    container.classList.add('active');
    overlay.classList.add('active');
  }

  function closePortfolioModal(){
    const container = document.querySelector('[data-portfolio-modal-container]');
    const overlay = document.querySelector('[data-portfolio-overlay]');
    if (container) container.classList.remove('active');
    if (overlay) overlay.classList.remove('active');
  }

  document.addEventListener('DOMContentLoaded', loadPortfolioProjects);
})();
