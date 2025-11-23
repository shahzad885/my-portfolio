'use strict';
/**
 * Dynamic Projects Loader (Supabase)
 * Replace placeholder Supabase credentials below.
 * Table: projects (id, title, description, image_url, project_url, created_at, user_id)
 * Adjust if you extend schema.
 */
(function(){
  // Using public anon key (safe for client usage). Consider moving to an env-injected build if you adopt a bundler.
  const SUPABASE_URL = 'https://kijaowsmujylkrowveqs.supabase.co';
  const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtpamFvd3NtdWp5bGtyb3d2ZXFzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4NzM1MjgsImV4cCI6MjA3OTQ0OTUyOH0.Ih-ch6pFRksr1VIotWp_iIDHZ8xJYCGYNOEDja81XdI';

  if (!window.supabase || !window.supabase.createClient) {
    console.error('Supabase library not loaded before projects.js');
    return;
  }

  const client = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

  let cachedProjects = [];

  async function loadProjects(){
    const listEl = document.getElementById('projects-list');
    const loadingEl = document.getElementById('projects-loading');
    if(!listEl){ return; }

    try {
      const { data, error } = await client
        .from('projects')
        .select('id,title,description,image_url,project_url,created_at,link_type,stack')
        .order('created_at', { ascending: false });

      if (error) { throw error; }

      if (!data || data.length === 0) {
        if (loadingEl) { loadingEl.textContent = 'No projects found.'; }
        return;
      }

      if (loadingEl) { loadingEl.remove(); }

      cachedProjects = data;

      data.forEach((row, idx) => {
        const li = document.createElement('li');
        li.className = 'blog-post-item';
        li.dataset.projectIndex = idx;
        const imgSrc = row.image_url || './assets/images/blog-1.jpg';
        const created = row.created_at ? new Date(row.created_at) : new Date();
        const dateStr = created.toLocaleDateString(undefined, { year: 'numeric', month: 'short', day: 'numeric' });
        const projectUrl = row.project_url || '#';
        const stackArr = normalizeStack(row.stack);
        const stackChips = stackArr.slice(0,4).map(s => `<span class="stack-chip" style="background:var(--onyx);color:var(--light-gray);padding:3px 8px;border-radius:6px;font-size:10px;">${escapeHtml(s)}</span>`).join(' ');
        const linkIcon = getIconForLinkType(row.link_type);
        li.innerHTML = `
          <figure class="blog-banner-box" style="cursor:pointer;">
            <img src="${imgSrc}" alt="${escapeHtml(row.title)}" loading="lazy" onerror="this.src='./assets/images/blog-1.jpg'">
          </figure>
          <div class="blog-content" style="cursor:pointer;">
            <div class="blog-meta">
              <p class="blog-category">${escapeHtml(row.link_type || 'Project')}</p>
              <span class="dot"></span>
              <time datetime="${row.created_at || ''}">${dateStr}</time>
            </div>
            <h3 class="h3 blog-item-title">${escapeHtml(row.title)}</h3>
            <div class="project-stack-inline" style="display:flex;flex-wrap:wrap;gap:6px;margin:6px 0 4px;">${stackChips}</div>
            <a href="${projectUrl}" target="_blank" rel="noopener" onclick="event.stopPropagation();" style="font-size:11px;color:var(--orange-yellow-crayola);display:inline-flex;align-items:center;gap:4px;"><ion-icon name="${linkIcon}"></ion-icon> Visit</a>
          </div>`;
        li.addEventListener('click', (e) => {
          if (!e.target.closest('a')) openProjectModal(idx);
        });
        listEl.appendChild(li);
      });
    } catch(err){
      console.error('Failed to load projects:', err);
      if (loadingEl) { loadingEl.textContent = 'Failed to load projects.'; }
    }
  }

  function escapeHtml(str){
    return (str || '').replace(/[&<>"']/g, function(m){
      return ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;','\'':'&#39;'}[m]);
    });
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
    return 'globe-outline'; // Default for Website
  }

  function openProjectModal(index){
    const project = cachedProjects[index];
    if (!project) return;
    const container = document.querySelector('[data-project-modal-container]');
    const overlay = document.querySelector('[data-project-overlay]');
    const img = document.querySelector('[data-project-modal-img]');
    const titleEl = document.querySelector('[data-project-modal-title]');
    const timeEl = document.querySelector('[data-project-modal-time]');
    const stackEl = document.querySelector('[data-project-modal-stack]');
    const textEl = document.querySelector('[data-project-modal-text]');
    const linkEl = document.querySelector('[data-project-modal-link]');
    if (!container) return;
    img.src = project.image_url || './assets/images/blog-1.jpg';
    img.alt = project.title || 'Project image';
    titleEl.textContent = project.title || '';
    timeEl.dateTime = project.created_at || '';
    const created = project.created_at ? new Date(project.created_at) : new Date();
    timeEl.textContent = created.toLocaleDateString(undefined,{year:'numeric',month:'short',day:'numeric'});
    const stackArr = normalizeStack(project.stack);
    stackEl.innerHTML = stackArr.map(s => `<span class="stack-chip" style="background:var(--onyx);color:var(--light-gray);padding:4px 10px;border-radius:8px;font-size:11px;">${escapeHtml(s)}</span>`).join('');
    textEl.innerHTML = `<p style="line-height:1.5;">${escapeHtml(project.description || '')}</p>`;
    const modalLinkIcon = getIconForLinkType(project.link_type);
    linkEl.href = project.project_url || '#';
    linkEl.innerHTML = `<ion-icon name="${modalLinkIcon}"></ion-icon><span>Visit ${escapeHtml(project.link_type || 'Project')}</span>`;
    container.classList.add('active');
    overlay.classList.add('active');
  }

  function closeProjectModal(){
    const container = document.querySelector('[data-project-modal-container]');
    const overlay = document.querySelector('[data-project-overlay]');
    if (container) container.classList.remove('active');
    if (overlay) overlay.classList.remove('active');
  }

  document.addEventListener('DOMContentLoaded', () => {
    loadProjects();
    const closeBtn = document.querySelector('[data-project-modal-close-btn]');
    const overlay = document.querySelector('[data-project-overlay]');
    if (closeBtn) closeBtn.addEventListener('click', closeProjectModal);
    if (overlay) overlay.addEventListener('click', closeProjectModal);
  });
})();
