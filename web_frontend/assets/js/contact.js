(function(){
  // Replace these placeholders with your actual EmailJS credentials.
  const EMAILJS_PUBLIC_KEY = 'YOUR_PUBLIC_KEY'; // e.g. "gYxAbC12345"
  const EMAILJS_SERVICE_ID = 'YOUR_SERVICE_ID'; // e.g. "service_xxxxx"
  const EMAILJS_TEMPLATE_ID = 'YOUR_TEMPLATE_ID'; // e.g. "template_yyyyy"

  // Initialize EmailJS
  if (window.emailjs && EMAILJS_PUBLIC_KEY !== 'YOUR_PUBLIC_KEY') {
    emailjs.init(EMAILJS_PUBLIC_KEY);
  }

  const form = document.getElementById('contact-form');
  const statusEl = document.getElementById('contact-status');
  const btnTextEl = document.getElementById('contact-btn-text');

  function setStatus(msg, ok){
    statusEl.textContent = msg;
    statusEl.style.color = ok ? 'var(--green-yellow)' : 'var(--orange-yellow-crayola)';
  }

  function validateEmail(email){
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  }

  if(form){
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      statusEl.textContent = '';

      const fullName = form.fullname.value.trim();
      const fromEmail = form.email.value.trim();
      const message = form.message.value.trim();

      if(!fullName || !fromEmail || !message){
        setStatus('Please fill in all fields.', false);
        return;
      }
      if(!validateEmail(fromEmail)){
        setStatus('Invalid email address.', false);
        return;
      }

      if (!window.emailjs){
        setStatus('Email service not loaded.', false);
        return;
      }
      if (EMAILJS_PUBLIC_KEY === 'YOUR_PUBLIC_KEY'){
        setStatus('Configure EmailJS credentials in contact.js first.', false);
        return;
      }

      btnTextEl.textContent = 'Sending...';

      try {
        const templateParams = {
          user_name: fullName,
          user_email: fromEmail,
          message: message,
          to_email: 'Shahzadktk885@gmail.com' // destination (your inbox)
        };

        const result = await emailjs.send(EMAILJS_SERVICE_ID, EMAILJS_TEMPLATE_ID, templateParams);
        setStatus('Message sent successfully! ✅', true);
        form.reset();
      } catch(err){
        console.error('EmailJS send failed:', err);
        setStatus('Failed to send. Please try again later.', false);
      } finally {
        btnTextEl.textContent = 'Send Message';
      }
    });
  }
})();
