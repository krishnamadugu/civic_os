(() => {
  const dialog = document.getElementById('sign-in-dialog');
  const form = document.getElementById('sign-in-form');
  const hint = document.getElementById('sign-in-hint');
  const error = document.getElementById('sign-in-error');
  const submit = form.querySelector('button[type="submit"]');
  let mode = 'browser';

  async function checkMode() {
    try {
      const response = await fetch('/api/session', {
        credentials: 'same-origin',
        headers: { Accept: 'application/json' },
        cache: 'no-store',
      });
      if (!response.ok) return 'browser';
      const session = await response.json();
      if (session.role) {
        location.assign('/workspace/');
        return 'signed-in';
      }
      return 'server';
    } catch (_) {
      return 'browser';
    }
  }

  async function open(event) {
    event.preventDefault();
    error.textContent = '';
    dialog.showModal();
    document.body.classList.add('sign-in-open');
    form.elements.email.focus();
    mode = await checkMode();
    if (!dialog.open) return;
    hint.textContent = mode === 'server'
      ? 'Use the local demo credentials and verification code 000000.'
      : 'Public demo credentials: demo@civicos.test / riverstone / 000000.';
  }

  function close() {
    dialog.close();
    document.body.classList.remove('sign-in-open');
  }

  document.querySelectorAll('[data-open-sign-in]').forEach(link =>
    link.addEventListener('click', open));
  dialog.querySelector('.sign-in-close').addEventListener('click', close);
  dialog.addEventListener('click', event => {
    if (event.target === dialog) close();
  });
  dialog.addEventListener('close', () => document.body.classList.remove('sign-in-open'));

  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (mode === 'signed-in') return;
    error.textContent = '';
    const email = form.elements.email.value.trim().toLowerCase();
    const password = form.elements.password.value;
    const code = form.elements.code.value.trim();
    submit.disabled = true;
    try {
      if (mode === 'browser') {
        if (email !== 'demo@civicos.test' || password !== 'riverstone' || code !== '000000') {
          throw new Error('Use the public demo credentials shown below the fields.');
        }
        location.assign('/workspace/?demo=workspace');
        return;
      }
      const response = await fetch('/api/session/sign-in', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password, code }),
      });
      if (!response.ok) {
        const result = await response.json().catch(() => ({}));
        throw new Error(typeof result.detail === 'string' ? result.detail : 'Check the demo credentials.');
      }
      location.assign('/workspace/');
    } catch (cause) {
      error.textContent = cause.message || 'Could not sign in. Try again.';
      submit.disabled = false;
    }
  });
})();
