document.addEventListener('DOMContentLoaded', () => {
  const registrationForm = document.querySelector('.registration-form');
  if (!registrationForm) return;

  const usernameInput = document.getElementById('user_username');
  const passwordInput = document.getElementById('user_password');
  const passwordConfirmationInput = document.getElementById('user_password_confirmation');
  const submitButton = registrationForm.querySelector('input[type="submit"]');

  // Create feedback elements
  const usernameFeedback = document.createElement('div');
  usernameFeedback.className = 'invalid-feedback';
  usernameInput.parentNode.appendChild(usernameFeedback);

  const passwordFeedback = document.createElement('div');
  passwordFeedback.className = 'invalid-feedback';
  passwordInput.parentNode.appendChild(passwordFeedback);

  const passwordConfirmFeedback = document.createElement('div');
  passwordConfirmFeedback.className = 'invalid-feedback';
  passwordConfirmationInput.parentNode.appendChild(passwordConfirmFeedback);

  let usernameValid = false;
  let passwordValid = false;
  let passwordsMatch = false;

  // Username validation with debouncing
  let usernameTimeout;
  usernameInput.addEventListener('input', () => {
    clearTimeout(usernameTimeout);
    const username = usernameInput.value;

    if (username.length === 0) {
      usernameInput.classList.remove('is-valid', 'is-invalid');
      usernameFeedback.textContent = '';
      usernameValid = false;
      updateSubmitButton();
      return;
    }

    // Show loading state
    usernameInput.classList.remove('is-valid', 'is-invalid');
    usernameFeedback.textContent = 'Checking...';
    usernameFeedback.style.display = 'block';

    usernameTimeout = setTimeout(async () => {
      try {
        const response = await fetch(`/users/check_username?username=${encodeURIComponent(username)}`);
        const data = await response.json();

        if (data.available) {
          usernameInput.classList.remove('is-invalid');
          usernameInput.classList.add('is-valid');
          usernameFeedback.style.display = 'none';
          usernameValid = true;
        } else {
          usernameInput.classList.remove('is-valid');
          usernameInput.classList.add('is-invalid');
          usernameFeedback.textContent = data.message;
          usernameFeedback.style.display = 'block';
          usernameValid = false;
        }
        updateSubmitButton();
      } catch (error) {
        console.error('Error checking username:', error);
      }
    }, 500); // Debounce for 500ms
  });

  // Password validation
  passwordInput.addEventListener('input', () => {
    const password = passwordInput.value;

    if (password.length === 0) {
      passwordInput.classList.remove('is-valid', 'is-invalid');
      passwordFeedback.textContent = '';
      passwordValid = false;
    } else if (password.length < 6) {
      passwordInput.classList.remove('is-valid');
      passwordInput.classList.add('is-invalid');
      passwordFeedback.textContent = 'Password must be at least 6 characters';
      passwordFeedback.style.display = 'block';
      passwordValid = false;
    } else {
      passwordInput.classList.remove('is-invalid');
      passwordInput.classList.add('is-valid');
      passwordFeedback.style.display = 'none';
      passwordValid = true;
    }

    // Also check password confirmation match when password changes
    checkPasswordMatch();
    updateSubmitButton();
  });

  // Password confirmation validation
  passwordConfirmationInput.addEventListener('input', checkPasswordMatch);

  function checkPasswordMatch() {
    const password = passwordInput.value;
    const confirmation = passwordConfirmationInput.value;

    if (confirmation.length === 0) {
      passwordConfirmationInput.classList.remove('is-valid', 'is-invalid');
      passwordConfirmFeedback.textContent = '';
      passwordsMatch = false;
    } else if (password !== confirmation) {
      passwordConfirmationInput.classList.remove('is-valid');
      passwordConfirmationInput.classList.add('is-invalid');
      passwordConfirmFeedback.textContent = 'Passwords do not match';
      passwordConfirmFeedback.style.display = 'block';
      passwordsMatch = false;
    } else {
      passwordConfirmationInput.classList.remove('is-invalid');
      passwordConfirmationInput.classList.add('is-valid');
      passwordConfirmFeedback.style.display = 'none';
      passwordsMatch = true;
    }
    updateSubmitButton();
  }

  function updateSubmitButton() {
    const allValid = usernameValid && passwordValid && passwordsMatch;
    
    if (allValid) {
      submitButton.disabled = false;
      submitButton.classList.remove('btn-secondary');
      submitButton.classList.add('btn-primary');
    } else {
      submitButton.disabled = true;
      submitButton.classList.remove('btn-primary');
      submitButton.classList.add('btn-secondary');
    }
  }

  // Initial state
  updateSubmitButton();
});