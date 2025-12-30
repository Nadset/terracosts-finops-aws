const API_BASE_URL = '/api';

export const finopsService = {
  getScore: async () => {
    // Le ?t=${Date.now()} est la clé : il rend l'URL unique à chaque milliseconde
    // On retire aussi le double "/api" si nécessaire
    const response = await fetch(`${API_BASE_URL}/score?t=${Date.now()}`); 
    
    if (!response.ok) throw new Error('Erreur réseau');
    return response.json();
  },

  sendReport: async () => {
    // On ajoute aussi le cache buster ici pour être certain de ne pas re-poster une vieille requête
    const response = await fetch(`${API_BASE_URL}/send-report?t=${Date.now()}`, { 
      method: 'POST' 
    });
    
    if (!response.ok) throw new Error('Erreur lors du scan');
    return response.json();
  }
};
