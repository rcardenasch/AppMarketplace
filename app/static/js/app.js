
// Preferencia de tema (claro/oscuro) persistida localmente.
(function initTheme() {
  const root = document.documentElement;
  const buttons = () => document.querySelectorAll('[data-theme-toggle]');
  function applyTheme(theme) {
    const dark = theme === 'dark';
    root.dataset.theme = dark ? 'dark' : 'light';
    try { localStorage.setItem('marketplace-theme', dark ? 'dark' : 'light'); } catch (_) {}
    buttons().forEach(button => {
      const icon = button.querySelector('i');
      if (icon) icon.className = dark ? 'bi bi-sun' : 'bi bi-moon-stars';
      else button.innerHTML = dark ? '<i class="bi bi-sun"></i>' : '<i class="bi bi-moon-stars"></i>';
      button.setAttribute('aria-label', dark ? 'Activar modo claro' : 'Activar modo noche');
      button.setAttribute('title', dark ? 'Modo claro' : 'Modo noche');
    });
  }
  applyTheme(root.dataset.theme === 'dark' ? 'dark' : 'light');
  document.addEventListener('click', event => {
    const button = event.target.closest('[data-theme-toggle]');
    if (!button) return;
    applyTheme(root.dataset.theme === 'dark' ? 'light' : 'dark');
  });
})();

function showAlert(icon, message) {
  return Swal.fire({
    icon,
    text: message,
    confirmButtonText: 'Aceptar',
    confirmButtonColor: '#3858d6'
  });
}

async function apiFetch(url, options = {}) {
  const method = (options.method || 'GET').toUpperCase();
  const headers = new Headers(options.headers || {});
  const token = document.querySelector('meta[name="csrf-token"]')?.content;

  if (token && !['GET', 'HEAD', 'OPTIONS'].includes(method)) {
    headers.set('X-CSRFToken', token);
  }
  if (options.body && !(options.body instanceof FormData) && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }

  let response;
  try {
    response = await fetch(url, {...options, method, headers});
  } catch (error) {
    await showAlert('error', 'No fue posible conectar con el servidor.');
    throw error;
  }

  const data = await response.json().catch(() => ({
    ok: false,
    message: 'El servidor devolvió una respuesta no válida.'
  }));

  if (response.status === 401) {
    window.location.href = '/login';
  }
  return {response, data};
}

document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('table.datatable').forEach(table => {
    if (window.DataTable) {
      new DataTable(table, {
        pageLength: 10,
        lengthMenu: [10, 25, 50, 100],
        order: [],
        language: {
          url: 'https://cdn.datatables.net/plug-ins/2.1.8/i18n/es-ES.json'
        }
      });
    }
  });
});


// Sidebar: colapsable en escritorio y drawer en móviles.
document.addEventListener('DOMContentLoaded', () => {
  const body = document.body;
  const sidebar = document.getElementById('appSidebar');
  const scrim = document.querySelector('.sidebar-mobile-scrim');
  if (sidebar) {
    try { if (localStorage.getItem('marketplace-sidebar-collapsed') === '1') body.classList.add('sidebar-collapsed'); } catch (_) {}
    document.querySelectorAll('[data-sidebar-toggle]').forEach(btn => btn.addEventListener('click', () => {
      body.classList.toggle('sidebar-collapsed');
      try { localStorage.setItem('marketplace-sidebar-collapsed', body.classList.contains('sidebar-collapsed') ? '1' : '0'); } catch (_) {}
    }));
    document.querySelectorAll('[data-sidebar-open]').forEach(btn => btn.addEventListener('click', () => body.classList.add('sidebar-mobile-open')));
    document.querySelectorAll('[data-sidebar-close]').forEach(btn => btn.addEventListener('click', () => body.classList.remove('sidebar-mobile-open')));
  }
});

// Desbloquea guardar/continuar automáticamente al completar los campos mínimos.
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('form').forEach(form => {
    const buttons = [...form.querySelectorAll('button[type="submit"],button:not([type]),input[type="submit"]')];
    const required = [...form.querySelectorAll('input[required],select[required],textarea[required]')];
    if (!buttons.length || !required.length) return;
    const update = () => {
      const valid = required.every(field => {
        if (field.type === 'checkbox' || field.type === 'radio') {
          const group = [...form.querySelectorAll(`[name="${CSS.escape(field.name)}"]`)];
          return group.some(x => x.checked);
        }
        return field.checkValidity() && String(field.value || '').trim().length > 0;
      });
      buttons.forEach(button => { button.disabled = !valid; button.classList.toggle('is-locked', !valid); });
    };
    required.forEach(field => ['input','change','blur'].forEach(event => field.addEventListener(event, update)));
    update();
  });
});


// Tooltips accesibles para botones de solo icono.
document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('[data-bs-toggle="tooltip"], .icon-action[title]').forEach(el => {
    if (window.bootstrap?.Tooltip) new bootstrap.Tooltip(el, { trigger: 'hover focus', boundary: 'window' });
  });
});
