// Progressive enhancement: forms, password rules and CSRF still work without JavaScript.
(() => {
  'use strict';
  for (const form of document.querySelectorAll('form[data-auth-form]')) {
    for (const field of form.querySelectorAll('input[type="password"]')) {
      const row = document.createElement('div');
      row.className = 'auth-input';
      const toggle = document.createElement('button');
      toggle.type = 'button';
      toggle.setAttribute('aria-controls', field.id);
      const label = field.labels[0]?.textContent.split('(')[0].replace('*', '').trim() || 'mật khẩu';
      function reveal(show) {
        field.type = show ? 'text' : 'password';
        toggle.textContent = show ? 'Ẩn' : 'Hiện';
        toggle.setAttribute('aria-label', toggle.textContent + ' ' + label.toLowerCase());
      }
      toggle.addEventListener('click', () => reveal(field.type === 'password'));
      field.before(row);
      row.append(field, toggle);
      reveal(false);
      const caps = document.createElement('small');
      caps.className = 'auth-caps';
      caps.setAttribute('role', 'status');
      caps.textContent = 'Bạn đang bật Caps Lock.';
      caps.hidden = true;
      row.after(caps);
      field.addEventListener('keyup', event => { caps.hidden = !event.getModifierState('CapsLock'); });
      field.addEventListener('blur', () => { caps.hidden = true; });
      window.addEventListener('pagehide', () => reveal(false));
    }

    const next = form.querySelector('input[autocomplete="new-password"]');
    const confirmation = form.elements.namedItem('confirmPassword');
    if (next && confirmation) {
      const validate = () => {
        const value = next.value;
        const tooLong = new TextEncoder().encode(value).length > 72;
        next.setCustomValidity(tooLong ? 'Mật khẩu vượt quá 72 byte UTF-8. Hãy dùng mật khẩu ngắn hơn.'
          : value && ([...value].length < 12 || !/\p{L}/u.test(value) || !/\p{Nd}/u.test(value))
            ? 'Mật khẩu cần từ 12 ký tự, gồm cả chữ và số.' : '');
        confirmation.setCustomValidity(confirmation.value && confirmation.value !== value
          ? 'Hai mật khẩu không trùng nhau.' : '');
      };
      next.addEventListener('input', validate);
      confirmation.addEventListener('input', validate);
    }
  }
})();
