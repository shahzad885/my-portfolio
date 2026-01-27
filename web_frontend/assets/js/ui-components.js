// UI Components JavaScript - Fetch and display from Supabase
// File: assets/js/ui-components.js

// Initialize Supabase client
 const SUPABASE_URL = 'https://kijaowsmujylkrowveqs.supabase.co';
  const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtpamFvd3NtdWp5bGtyb3d2ZXFzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4NzM1MjgsImV4cCI6MjA3OTQ0OTUyOH0.Ih-ch6pFRksr1VIotWp_iIDHZ8xJYCGYNOEDja81XdI';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Fetch UI Components from Supabase
async function fetchUIComponents() {
  const loadingElement = document.getElementById('components-loading');
  const componentsList = document.getElementById('components-list');

  try {
    const { data, error } = await supabase
      .from('ui_components')
      .select('*')
      .order('created_at', { ascending: false });

    if (error) throw error;

    // Hide loading message
    if (loadingElement) loadingElement.style.display = 'none';

    if (!data || data.length === 0) {
      componentsList.innerHTML = '<p style="padding:20px;color:var(--light-gray);">No UI components available yet.</p>';
      return;
    }

    // Render components
    renderComponents(data);
  } catch (error) {
    console.error('Error fetching UI components:', error);
    if (loadingElement) loadingElement.style.display = 'none';
    componentsList.innerHTML = '<p style="padding:20px;color:var(--bittersweet-shimmer);">Failed to load UI components.</p>';
  }
}

// Render UI components
function renderComponents(components) {
  const componentsList = document.getElementById('components-list');
  componentsList.innerHTML = '';

  components.forEach(component => {
    const componentItem = createComponentCard(component);
    componentsList.appendChild(componentItem);
  });
}

// Create individual component card
function createComponentCard(component) {
  const li = document.createElement('li');
  li.className = 'component-item';
  li.setAttribute('data-filter-item', '');
  li.setAttribute('data-category', 'all');

  // Build tech stacks HTML
  const techStacksHTML = component.tech_stacks && component.tech_stacks.length > 0
    ? `<div class="component-tech-stacks">
        ${component.tech_stacks.map(tech => `<span class="tech-tag">${tech}</span>`).join('')}
      </div>`
    : '';

  // Build action buttons HTML
  const actionsHTML = `
    <div class="component-actions">
      ${component.demo_url ? `<a href="${component.demo_url}" target="_blank" class="component-action-btn demo-btn" title="View Demo">
        <ion-icon name="eye-outline"></ion-icon>
        <span>Demo</span>
      </a>` : ''}
      ${component.source_code_url ? `<a href="${component.source_code_url}" target="_blank" class="component-action-btn code-btn" title="View Source">
        <ion-icon name="code-slash-outline"></ion-icon>
        <span>Code</span>
      </a>` : ''}
    </div>
  `;

  li.innerHTML = `
    <div class="component-card">
      <figure class="component-banner">
        ${component.image_url 
          ? `<img src="${component.image_url}" alt="${component.title}" loading="lazy">`
          : `<div class="component-placeholder">
              <ion-icon name="image-outline"></ion-icon>
            </div>`
        }
      </figure>

      <div class="component-content">
        <h3 class="component-title">${component.title}</h3>
        <p class="component-description">${component.description}</p>
        ${techStacksHTML}
        ${actionsHTML}
      </div>
    </div>
  `;

  return li;
}

// Initialize filtering
function initializeComponentFilters() {
  const filterButtons = document.querySelectorAll('[data-component-filter-btn]');
  const selectButtons = document.querySelectorAll('[data-component-select-item]');
  const filterSelect = document.querySelector('[data-component-select]');
  const selectValue = document.querySelector('[data-component-select-value]');
  const selectList = document.querySelector('.component-select-list');

  // Filter button click
  filterButtons.forEach(button => {
    button.addEventListener('click', function() {
      const filterValue = this.textContent.toLowerCase().trim();
      filterComponents(filterValue);
      
      // Update active state
      filterButtons.forEach(btn => btn.classList.remove('active'));
      this.classList.add('active');
    });
  });

  // Mobile select functionality
  if (filterSelect) {
    filterSelect.addEventListener('click', function() {
      this.classList.toggle('active');
    });
  }

  selectButtons.forEach(button => {
    button.addEventListener('click', function() {
      const filterValue = this.textContent.toLowerCase().trim();
      filterComponents(filterValue);
      
      if (selectValue) selectValue.textContent = this.textContent;
      if (filterSelect) filterSelect.classList.remove('active');
    });
  });
}

// Filter components by category
function filterComponents(category) {
  const componentItems = document.querySelectorAll('.component-item');
  
  componentItems.forEach(item => {
    if (category === 'all') {
      item.classList.add('active');
    } else {
      const itemCategory = item.getAttribute('data-category');
      if (itemCategory === category || itemCategory === 'all') {
        item.classList.add('active');
      } else {
        item.classList.remove('active');
      }
    }
  });
}

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
  // Check if we're on the components page
  const componentsSection = document.querySelector('[data-page="components"]');
  if (componentsSection) {
    fetchUIComponents();
    initializeComponentFilters();
  }
});

// Export for use in other scripts if needed
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { fetchUIComponents, filterComponents };
}
