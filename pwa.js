(() => {
  const button = document.getElementById('installCinema');
  let installPrompt;

  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    installPrompt = event;
    button.hidden = false;
  });

  button.addEventListener('click', async () => {
    const prompt = installPrompt;
    if (!prompt) return;
    installPrompt = null;
    button.hidden = true;
    try {
      await prompt.prompt();
    } catch (error) {
      console.warn('Cinema History installation prompt failed', error);
    }
  });

  window.addEventListener('appinstalled', () => {
    installPrompt = null;
    button.hidden = true;
  });

  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('./sw.js').catch(error => {
      console.warn('Cinema History service worker could not register', error);
    });
  }
})();
