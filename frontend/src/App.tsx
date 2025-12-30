import React, { useState, useEffect } from 'react';
import {
  ShieldCheck,
  AlertTriangle,
  Server,
  Zap,
  Loader2,
  Play,
  Database,
  Cloud,
  Euro,
  Clock,
  LogOut
} from 'lucide-react';
import Login from './components/Login';

// --- TYPES TYPESCRIPT ---
interface ResourceInfo {
  type?: string;
  monthly_cost?: number;
  state?: string;
  tags?: { [key: string]: string };
}

interface ReportData {
  total_cost: number;
  last_scan: string;
  score?: { global: number };
  resources?: {
    ec2: { [key: string]: ResourceInfo };
    rds: string[];
  };
  details?: {
    resources: {
      ec2: { [key: string]: ResourceInfo };
      rds: string[];
    };
    tagging_issues: any[];
  };
  tagging_issues?: any[];
}

// --- COMPOSANT TABLEAU ---
const ResourceTable: React.FC<{ resources: any }> = ({ resources }) => {
  if (!resources) return null;
  const ec2List = Object.entries(resources?.ec2 || {}) as [string, ResourceInfo][];
  const rdsList = (resources?.rds || []) as string[];

  return (
    <div className="mt-4 overflow-hidden border border-blue-800/50 rounded-2xl bg-slate-900/60 backdrop-blur-md">
      <table className="min-w-full divide-y divide-blue-800/50">
        <thead>
          <tr className="bg-blue-900/40">
            <th className="px-6 py-4 text-left text-xs font-bold text-blue-300 uppercase tracking-widest">Type</th>
            <th className="px-6 py-4 text-left text-xs font-bold text-blue-300 uppercase tracking-widest">Nom / Identifiant</th>
            <th className="px-6 py-4 text-left text-xs font-bold text-blue-300 uppercase tracking-widest text-right">Coût Mensuel</th>
            <th className="px-6 py-4 text-left text-xs font-bold text-blue-300 uppercase tracking-widest text-center">Statut</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-blue-800/30">
          {ec2List.map(([id, info]) => (
            <tr key={id} className="hover:bg-blue-800/20 transition-colors group">
              <td className="px-6 py-4">
                <div className="flex items-center gap-2 text-blue-400 font-bold">
                  <Server size={16} /> <span>EC2</span>
                </div>
              </td>
              <td className="px-6 py-4">
                <div className="text-sm font-bold text-white group-hover:text-blue-200 transition-colors">{info?.tags?.Name || "Sans Nom"}</div>
                <div className="text-xs font-mono text-blue-400/60">{id} • {info?.type}</div>
              </td>
              <td className="px-6 py-4 text-right font-black text-green-400">
                {info?.monthly_cost ? `${info.monthly_cost.toFixed(2)} €` : '0.00 €'}
              </td>
              <td className="px-6 py-4 text-center">
                <span className={`px-3 py-1 rounded-full text-[10px] font-black uppercase ${info?.state === 'running' ? 'bg-green-500/20 text-green-400 border border-green-500/30' : 'bg-amber-500/20 text-amber-400 border border-amber-500/30'}`}>
                  {info?.state || 'unknown'}
                </span>
              </td>
            </tr>
          ))}
          {rdsList.map((dbId) => (
            <tr key={dbId} className="hover:bg-blue-800/20 transition-colors group">
              <td className="px-6 py-4"><div className="flex items-center gap-2 text-cyan-400 font-bold"><Database size={16} /> <span>RDS</span></div></td>
              <td className="px-6 py-4 text-sm font-bold text-white uppercase">{dbId}</td>
              <td className="px-6 py-4 text-right font-black text-green-400">12.00 €</td>
              <td className="px-6 py-4 text-center"><span className="px-3 py-1 rounded-full text-[10px] font-black bg-cyan-500/20 text-cyan-400 border border-cyan-500/30">Active</span></td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

// --- COMPOSANT PRINCIPAL ---
export default function App(): JSX.Element {
  const [token, setToken] = useState<string | null>(localStorage.getItem('terracosts_token'));
  const [report, setReport] = useState<ReportData | null>(null);
  const [isScanning, setIsScanning] = useState<boolean>(false);
  const [loading, setLoading] = useState<boolean>(true);

  const handleLogout = () => {
    localStorage.removeItem('terracosts_token');
    setToken(null);
    setReport(null);
  };

  const fetchReport = async () => {
    if (!token) return;
    try {
      const res = await fetch('/api/report', {
        headers: { 'Authorization': `Bearer ${token}` }
      });
      if (res.status === 401) {
        handleLogout();
        return;
      }
      const data = await res.json();
      setReport(data);
    } catch (err) {
      console.error("Erreur API:", err);
    } finally {
      setLoading(false);
    }
  };

 const handleScan = async () => {
  setIsScanning(true); // 1. On lance l'animation du bouton
  
  try {
    const response = await fetch('/api/scan', {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${token}` }
    });

    if (response.ok) {
      // 2. On informe l'utilisateur immédiatement via une alerte navigateur
      // (Ou tu peux utiliser un "Toast" si tu as une bibliothèque de notifs)
      alert("🚀 Scan AWS lancé ! Le rapport sera prêt et envoyé par email dans quelques instants.");

      // 3. UX : On laisse le bouton tourner 5 secondes pour simuler le travail
      // Cela évite les doubles clics inutiles
      setTimeout(() => {
        setIsScanning(false);
        fetchReport(); // On rafraîchit les données après les 5 secondes
      }, 5000);

    } else {
      setIsScanning(false);
      alert("⚠️ Erreur : Impossible de contacter le serveur de scan.");
    }
  } catch (err) {
    console.error("Erreur Scan:", err);
    setIsScanning(false);
    alert("🔥 Erreur réseau lors du lancement du scan.");
  }
};

  useEffect(() => {
    if (token) fetchReport();
    else setLoading(false);
  }, [token]);

  if (!token) return <Login setToken={setToken} />;

  if (loading && !report) {
    return (
      <div className="min-h-screen bg-[#0F172A] flex flex-col items-center justify-center text-blue-400">
        <Loader2 className="animate-spin mb-4" size={48} />
        <p className="font-black tracking-widest uppercase text-xs">Accès Architecte...</p>
      </div>
    );
  }

  // Calculs KPI sécurisés
  const ec2Count = Object.keys(report?.details?.resources?.ec2 || report?.resources?.ec2 || {}).length;
  const rdsCount = (report?.details?.resources?.rds || report?.resources?.rds || []).length;
  const totalCost = report?.total_cost || 0;
  const taggingAlerts = (report?.details?.tagging_issues || report?.tagging_issues || []).length;

  return (
    <div className="min-h-screen bg-[#0F172A] bg-gradient-to-br from-[#0F172A] via-[#1E293B] to-[#0F172A] p-6 lg:p-12 font-sans text-slate-100">
      <div className="max-w-7xl mx-auto">
        <header className="flex flex-col md:flex-row justify-between items-center gap-6 mb-12">
          <div className="flex items-center gap-5">
            <div className="p-4 bg-blue-600 rounded-2xl shadow-blue-500/30 border border-blue-400/30"><Cloud className="text-white" size={32} /></div>
            <div>
              <h1 className="text-4xl font-black tracking-tighter text-white uppercase">TerraCosts <span className="text-blue-400 italic">Pro</span></h1>
              <div className="flex items-center gap-2">
                <p className="text-blue-400/60 font-bold text-xs uppercase tracking-[0.3em]">Architect: Nader</p>
                <button onClick={handleLogout} className="text-red-400 hover:text-red-300 text-[10px] font-black uppercase flex items-center gap-1 border-l border-slate-700 pl-3 ml-2">
                  <LogOut size={12} /> Déconnexion
                </button>
              </div>
            </div>
          </div>
          <button onClick={handleScan} disabled={isScanning} className={`flex items-center gap-3 px-8 py-4 rounded-2xl font-black text-xs tracking-[0.2em] transition-all border ${isScanning ? 'bg-slate-800 text-slate-500 border-slate-700' : 'bg-white text-slate-900 hover:bg-blue-500 hover:text-white border-white'}`}>
            {isScanning ? <Loader2 className="animate-spin" /> : <Play size={16} fill="currentColor" />}
            {isScanning ? 'SCANNING AWS...' : 'EXECUTE FULL SCAN'}
          </button>
        </header>

        {report && (
          <div className="space-y-10">
            <section className="grid grid-cols-1 md:grid-cols-4 gap-6">
              {[
                { label: 'Budget Mensuel', val: `${totalCost} €`, icon: Euro, color: 'text-green-400', bg: 'bg-green-500/10' },
                { label: 'Ressources Cloud', val: ec2Count + rdsCount, icon: Server, color: 'text-blue-400', bg: 'bg-blue-500/10' },
                { label: 'FinOps Score', val: `${report?.score?.global || 0}%`, icon: ShieldCheck, color: 'text-cyan-400', bg: 'bg-cyan-500/10' },
                { label: 'Alertes Tags', val: taggingAlerts, icon: AlertTriangle, color: 'text-red-400', bg: 'bg-red-500/10' }
              ].map((kpi, i) => (
                <div key={i} className="bg-slate-900/40 border border-blue-800/30 p-6 rounded-3xl flex flex-col justify-between hover:border-blue-500/50 transition-all group">
                  <div className="flex justify-between items-start mb-4">
                    <div className={`p-3 ${kpi.bg} rounded-xl ${kpi.color} group-hover:scale-110 transition-transform`}><kpi.icon size={20} /></div>
                    <span className="text-[10px] font-black text-blue-500/40 uppercase tracking-widest">Live</span>
                  </div>
                  <div>
                    <p className="text-blue-400/50 font-bold text-[10px] uppercase tracking-widest mb-1">{kpi.label}</p>
                    <p className="text-3xl font-black text-white tracking-tighter">{kpi.val}</p>
                  </div>
                </div>
              ))}
            </section>

            <section className="bg-slate-900/40 border border-blue-800/30 p-8 lg:p-10 rounded-[2.5rem] backdrop-blur-lg shadow-2xl">
              <div className="flex items-center gap-4 mb-8">
                <div className="p-2 bg-yellow-400/10 rounded-lg text-yellow-400"><Zap size={24} fill="currentColor" /></div>
                <h2 className="text-2xl font-black text-white tracking-tight italic uppercase">Inventory Audit</h2>
              </div>
              <ResourceTable resources={report?.details?.resources || report?.resources} />
            </section>
          </div>
        )}
      </div>
    </div>
  );
}
