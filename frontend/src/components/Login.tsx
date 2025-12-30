import React, { useState } from 'react';
import { Cloud, Loader2, ShieldCheck, TrendingDown } from 'lucide-react';

// On définit le type de la fonction setToken reçue en paramètre
interface LoginProps {
  setToken: (token: string | null) => void;
}

const Login: React.FC<LoginProps> = ({ setToken }) => {
  const [username, setUsername] = useState<string>('');
  const [password, setPassword] = useState<string>('');
  const [error, setError] = useState<string>('');
  const [isLoading, setIsLoading] = useState<boolean>(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setIsLoading(true);

    const formData = new FormData();
    formData.append('username', username);
    formData.append('password', password);

    try {
      const response = await fetch('/api/auth/login', {
        method: 'POST',
        body: formData,
      });

      if (response.ok) {
        const data = await response.json();
        localStorage.setItem('terracosts_token', data.access_token);
        setToken(data.access_token);
      } else {
        setError('Identifiants invalides ou accès refusé');
      }
    } catch (err) {
      setError('Serveur injoignable (Vérifiez le Backend)');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#0F172A] flex items-center justify-center p-4">
      <div className="bg-slate-900/50 border border-blue-500/20 p-10 rounded-3xl backdrop-blur-xl w-full max-w-md shadow-2xl relative overflow-hidden">
        
        {/* Décoration en arrière-plan */}
        <div className="absolute -top-24 -right-24 w-48 h-48 bg-blue-600/10 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-24 -left-24 w-48 h-48 bg-indigo-600/10 rounded-full blur-3xl"></div>

        <div className="text-center mb-10 relative z-10">
          {/* Icône animée */}
          <div className="inline-block p-4 bg-blue-600 rounded-2xl mb-6 shadow-lg shadow-blue-500/30 animate-pulse">
            <ShieldCheck className="text-white" size={40} />
          </div>
          
          {/* Titre et Slogan */}
          <h2 className="text-3xl font-black text-white tracking-tighter uppercase mb-2">
            TerraCosts <span className="text-blue-400 font-light">PRO</span>
          </h2>
          
          <div className="flex items-center justify-center gap-2 mb-4">
            <TrendingDown size={16} className="text-emerald-400" />
            <p className="text-slate-300 text-sm font-medium tracking-wide">
              Optimisez. Analysez. Économisez.
            </p>
          </div>
          
          <div className="h-[1px] w-full bg-gradient-to-r from-transparent via-blue-500/50 to-transparent mb-6"></div>
          
          <p className="text-blue-400/50 text-[10px] font-bold uppercase tracking-[0.2em]">
            Console de Gestion IT Architecte
          </p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4 relative z-10">
          <div className="relative">
            <input
              type="text"
              placeholder="Nom d'utilisateur"
              className="w-full bg-[#0F172A]/80 border border-blue-800/50 rounded-xl p-4 text-white focus:outline-none focus:border-blue-500 focus:ring-1 focus:ring-blue-500 transition-all placeholder:text-slate-500"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              required
            />
          </div>
          
          <div className="relative">
            <input
              type="password"
              placeholder="Mot de passe"
              className="w-full bg-[#0F172A]/80 border border-blue-800/50 rounded-xl p-4 text-white focus:outline-none focus:border-blue-500 focus:ring-1 focus:ring-blue-500 transition-all placeholder:text-slate-500"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </div>

          <button
            type="submit"
            disabled={isLoading}
            className="w-full bg-blue-600 hover:bg-blue-500 text-white font-black py-4 rounded-xl transition-all active:scale-[0.98] shadow-lg shadow-blue-600/20 uppercase text-xs tracking-[0.15em] flex justify-center items-center gap-2 group"
          >
            {isLoading ? (
              <Loader2 className="animate-spin" size={18} />
            ) : (
              <>
                Se Connecter
                <Cloud size={16} className="group-hover:translate-x-1 transition-transform" />
              </>
            )}
          </button>
        </form>

        {error && (
          <div className="mt-6 p-4 bg-red-500/10 border border-red-500/20 rounded-xl text-red-400 text-center text-[11px] font-bold uppercase tracking-widest animate-shake">
             ⚠️ {error}
          </div>
        )}
        
        <p className="mt-8 text-center text-slate-500 text-[9px] uppercase tracking-widest">
          Version 1.2.0 &bull; Secure Cloud Infrastructure
        </p>
      </div>
    </div>
  );
};

export default Login;
