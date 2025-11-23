'use strict';
/**
 * Dynamic Blog Loader (Supabase)
 * Table: blogs
 * Recommended schema columns (adjust if already created):
 *   id: int8 (PK)
 *   title: text
 *   category: text
 *   excerpt: text  (short preview)
 *   content: text  (full article markdown or HTML)
 *   image_url: text (public URL to banner image)
 *   published_at: timestamptz
 *   author: text (optional)
 *   slug: text (optional unique for routing)
 *
 * Only title, category, excerpt, image_url, published_at used for list rendering here.
 */
(function(){
  const SUPABASE_URL = 'https://kijaowsmujylkrowveqs.supabase.co';
  const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtpamFvd3NtdWp5bGtyb3d2ZXFzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4NzM1MjgsImV4cCI6MjA3OTQ0OTUyOH0.Ih-ch6pFRksr1VIotWp_iIDHZ8xJYCGYNOEDja81XdI';

  if (!window.supabase || !window.supabase.createClient) {
    console.error('Supabase library not loaded before blogs.js');
    return;
  }
  const client = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

  let cachedBlogs = [];

  async function loadBlogs(){
    const listEl = document.getElementById('blog-posts-list');
    const loadingEl = document.getElementById('blog-loading');
    if(!listEl) return;
    try {
      const { data, error } = await client
        .from('blogs')
        .select('id,title,category,excerpt,content,image_url,published_at,author')
        .order('published_at', { ascending: false });
      if (error) throw error;
      if (!data || data.length === 0){
        if (loadingEl) loadingEl.textContent = 'No blog posts yet.';
        return;
      }
      if (loadingEl) loadingEl.remove();
      cachedBlogs = data;
      data.forEach((row, idx) => {
        const li = document.createElement('li');
        li.className = 'blog-post-item';
        const imgSrc = row.image_url || './assets/images/blog-1.jpg';
        const dt = row.published_at ? new Date(row.published_at) : new Date();
        const dateStr = dt.toLocaleDateString(undefined,{year:'numeric',month:'short',day:'numeric'});
        const category = row.category || 'General';
        const excerpt = row.excerpt || '';
        li.innerHTML = `
          <a href="#" data-blog-index="${idx}">
            <figure class="blog-banner-box">
              <img src="${escapeHtml(imgSrc)}" alt="${escapeHtml(row.title)}" loading="lazy" onerror="this.src='./assets/images/blog-1.jpg'">
            </figure>
            <div class="blog-content">
              <div class="blog-meta">
                <p class="blog-category">${escapeHtml(category)}</p>
                <span class="dot"></span>
                <time datetime="${row.published_at || ''}">${dateStr}</time>
              </div>
              <h3 class="h3 blog-item-title">${escapeHtml(row.title)}</h3>
              <p class="blog-text">${escapeHtml(excerpt)}</p>
            </div>
          </a>`;
        li.querySelector('a').addEventListener('click', (e) => {
          e.preventDefault();
          openBlogModal(idx);
        });
        listEl.appendChild(li);
      });
    } catch(err){
      console.error('Failed to load blogs:', err);
      if (loadingEl) loadingEl.textContent = 'Failed to load blog posts.';
    }
  }

  function escapeHtml(str){
    return (str || '').replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;','\'':'&#39;'}[m]));
  }

  // Modal support (reuse existing testimonials modal styling with new selectors)
  function ensureModalStructure(){
    if (document.querySelector('[data-blog-modal-container]')) return; // already
    const modal = document.createElement('div');
    modal.className = 'modal-container';
    modal.setAttribute('data-blog-modal-container','');
    modal.innerHTML = `
      <div class="overlay" data-blog-overlay></div>
      <section class="testimonials-modal blog-modal">
        <button class="modal-close-btn" data-blog-modal-close-btn><ion-icon name="close-outline"></ion-icon></button>
        <div class="modal-img-wrapper">
          <figure class="modal-avatar-box">
            <img src="./assets/images/blog-1.jpg" alt="Blog image" width="80" data-blog-modal-img>
          </figure>
          <img src="./assets/images/icon-quote.svg" alt="quote icon">
        </div>
        <div class="modal-content">
          <h4 class="h3 modal-title" data-blog-modal-title></h4>
          <time data-blog-modal-time></time>
          <div data-blog-modal-text style="margin-top:10px;line-height:1.55;"></div>
        </div>
      </section>`;
    document.body.appendChild(modal);
    modal.querySelector('[data-blog-modal-close-btn]').addEventListener('click', closeBlogModal);
    modal.querySelector('[data-blog-overlay]').addEventListener('click', closeBlogModal);
  }

  function openBlogModal(index){
    const post = cachedBlogs[index];
    if (!post) return;
    ensureModalStructure();
    const container = document.querySelector('[data-blog-modal-container]');
    const img = container.querySelector('[data-blog-modal-img]');
    const titleEl = container.querySelector('[data-blog-modal-title]');
    const timeEl = container.querySelector('[data-blog-modal-time]');
    const textEl = container.querySelector('[data-blog-modal-text]');
    const categoryEl = container.querySelector('[data-blog-modal-category]');
    const authorEl = container.querySelector('[data-blog-modal-author]');
    
    img.src = post.image_url || './assets/images/blog-1.jpg';
    img.alt = post.title || 'Blog image';
    img.style.width = '100%';
    img.style.height = 'auto';
    img.style.maxHeight = '300px';
    img.style.objectFit = 'cover';
    img.style.borderRadius = '12px';
    
    titleEl.textContent = post.title || '';
    const dt = post.published_at ? new Date(post.published_at) : new Date();
    timeEl.dateTime = post.published_at || '';
    timeEl.textContent = dt.toLocaleDateString(undefined,{year:'numeric',month:'short',day:'numeric'});
    
    if (categoryEl) categoryEl.textContent = post.category || 'General';
    if (authorEl && post.author) {
      authorEl.textContent = `By ${post.author}`;
      authorEl.style.display = 'block';
    } else if (authorEl) {
      authorEl.style.display = 'none';
    }
    
    // Display full content or excerpt
    if (post.content && post.content.trim() !== ''){
      textEl.innerHTML = convertContentToHtml(post.content);
    } else {
      textEl.innerHTML = `<p>${escapeHtml(post.excerpt || '')}</p>`;
    }
    
    container.classList.add('active');
    container.querySelector('[data-blog-overlay]').classList.add('active');
  }

  function closeBlogModal(){
    const container = document.querySelector('[data-blog-modal-container]');
    if (!container) return;
    container.classList.remove('active');
    container.querySelector('[data-blog-overlay]').classList.remove('active');
  }

  function convertContentToHtml(content){
    // Simple handling: if content contains HTML tags trust; else convert line breaks to <br>.
    if (/<[a-z][\s\S]*>/i.test(content)) return content;
    return content.split(/\n+/).map(p=>`<p>${escapeHtml(p)}</p>`).join('');
  }

  document.addEventListener('DOMContentLoaded', loadBlogs);
})();
