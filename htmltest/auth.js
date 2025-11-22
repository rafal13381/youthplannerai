// Authentication handlers
(function(){
  const openBtn = document.getElementById('openSignup');
  const closeBtn = document.getElementById('closeSignup');
  const drawer = document.getElementById('signupDrawer');
  const overlay = document.getElementById('drawerOverlay');
  const loginForm = document.getElementById('loginForm');
  const signupForm = document.getElementById('signupForm');
  
  // NOWA ZMIENNA: Przycisk Google
  const googleSignInBtn = document.getElementById('googleSignInBtn'); 

  if (!openBtn || !closeBtn || !drawer || !overlay) return;

  function openDrawer() {
    drawer.classList.add('open');
    drawer.setAttribute('aria-hidden', 'false');
    overlay.hidden = false;
  }

  function closeDrawer() {
    drawer.classList.remove('open');
    drawer.setAttribute('aria-hidden', 'true');
    overlay.hidden = true;
  }

  openBtn.addEventListener('click', openDrawer);
  closeBtn.addEventListener('click', closeDrawer);
  overlay.addEventListener('click', closeDrawer);

  // Login form handler
  loginForm.addEventListener('submit', function(e) {
    e.preventDefault();
    const email = document.getElementById('email').value;
    const password = document.getElementById('password').value;
    
    // W prawdziwej aplikacji tutaj następuje weryfikacja hasła
    // Dla tej symulacji - każdy email i hasło loguje
    
    // Store user data in localStorage
    const userData = {
      email: email,
      loggedIn: true,
      loginTime: new Date().toISOString()
    };
    
    localStorage.setItem('yougthplanner_user', JSON.stringify(userData));
    alert('Zalogowano pomyślnie!');
    
    // Redirect to main planner
    window.location.href = 'ymain.html';
  });

  // Signup form handler
  signupForm.addEventListener('submit', function(e) {
    e.preventDefault();
    const name = document.getElementById('su_name').value;
    const email = document.getElementById('su_email').value;
    const password = document.getElementById('su_password').value;
    
    if (password.length < 6) {
      alert('Hasło musi mieć co najmniej 6 znaków');
      return;
    }
    
    // Store user data
    const userData = {
      name: name,
      email: email,
      loggedIn: true,
      registeredTime: new Date().toISOString()
    };
    
    localStorage.setItem('yougthplanner_user', JSON.stringify(userData));
    alert('Rejestracja pomyślna! Zalogowano automatycznie.');
    
    // Redirect to main planner
    window.location.href = 'ymain.html';
  });
  
  // START: Obsługa przycisku Google (Symulacja)
  if (googleSignInBtn) {
    googleSignInBtn.addEventListener('click', function() {
      // W prawdziwej aplikacji tutaj następuje wywołanie biblioteki Google
      // np. gapi.load('auth2', function() { ... });
      
      // SYMULACJA LOGOWANIA GOOGLE:
      const userData = {
        email: 'user_google@yougthplanner.com', // Symulowany email
        loggedIn: true,
        loginTime: new Date().toISOString()
      };
      
      localStorage.setItem('yougthplanner_user', JSON.stringify(userData));
      alert('Zalogowano przez Google! (Symulacja)');
      
      // Przekierowanie do głównego planera
      window.location.href = 'ymain.html';
    });
  }
  // END: Obsługa przycisku Google

})();