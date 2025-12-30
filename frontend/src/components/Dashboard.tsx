import React, { useState, useEffect } from 'react';
import { Zap, RefreshCcw, Clock, CheckCircle, AlertTriangle, Tag, ArrowRight } from 'lucide-react';
import { FinOpsGauge } from './FinOpsGauge';
import { finopsService } from '../services/api';

export const Dashboard = () => {
  const [data, setData] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [sending, setSending] = useState(false);
  const [lastUpdate, setLastUpdate] = useState<string>(new Date().toLocaleTimeString());

  const loadData = async () => {
    try {
      const result = await finopsService.getScore();
      console.log("Données reçues de l'API:", result);
      setData(result);
      setLastUpdate(new Date().toLocaleTimeString());
    } catch (error) {
      console.error("Erreur de chargement:", error);
    } finally {
      setLoading(false);
    }
  };

  const handleScanAndSend = async () => {
    if (sending) return;
    setSending(true);
    try {
      await finopsService.sendReport();
      
      // IMPORTANT : On attend 3 secondes que le script Python finisse d'écrire en DB
      // avant de recharger pour être sûr de voir le nouveau score.
      setTimeout(async () => {
        await loadData();
        alert("✅ Audit AWS terminé avec succès !");
      }, 3000);

    } catch (error: any) {
      console.error("Erreur:", error);
      if (error.response?.status === 429) {
        alert("⏳ Un scan est déjà en cours.");
      } else {
        alert("❌ Le scan est lancé. Le score sera mis à jour dans quelques secondes.");
      }
    } finally {
      setSending(false);
    }
  };

  useEffect(() => {
    loadData();
    const interval = setInterval(loadData, 600000);
    return () => clearInterval(interval);
  }, []);

  if (loading) return (
    <div className="flex flex-col items-center justify-center h-screen font-sans text-blue-600 bg-slate-50">
      <RefreshCcw className="animate-spin mb-4" size={48} />
      <span className="font-bold tracking-widest uppercase text-xs">Initialisation FinOps...</span>
    </div>
  );

  // Normalisation des données pour l'affichage
  const globalScore = data?.score?.global ?? 0;
  const globalGrade = data?.score?.grade ?? 'N/A';
  
  // On récupère les listes depuis 'waste' et 'tagging_issues' envoyés par envoi_mail.py
  const wasteList = data?.waste || data?.sections?.waste || [];
  const taggingList = data?.tagging_issues || data?.sections?.tagging || [];

  return (
    <div className="max-w-6xl mx-auto p-8 font-sans animate-in fade-in duration-700">
      {/* Header */}
      <div className="flex justify-between items-center mb-10">
        <div>
          <h1 className="text-3xl font-black text-slate-900 tracking-tighter uppercase">
            TerraCosts <span className="text-blue-600">FinOps</span>
          </h1>
          <div className="flex items-center gap-2 text-slate-500 text-sm mt-1">
            <Clock size={14} />
            <span>Dernière synchronisation : {lastUpdate}</span>
          </div>
        </div>

        <button
          onClick={handleScanAndSend}
          disabled={sending}
          className={`flex items-center gap-2 px-8 py-4 rounded-2xl font-black uppercase text-xs tracking-widest transition-all shadow-xl active:scale-95 ${
            sending
              ? 'bg-slate-200 text-slate-500 cursor-not-allowed'
              : 'bg-blue-600 hover:bg-blue-700 text-white shadow-blue-500/20'
          }`}
        >
          {sending ? <RefreshCcw className="animate-spin" size={18} /> : <Zap size={18} fill="currentColor" />}
          {sending ? "Scan AWS en cours..." : "Lancer Audit & Email"}
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
        {/* Jauge de Score */}
        <div className="bg-white p-2 rounded-3xl shadow-sm border border-slate-100 flex justify-center items-center">
          <FinOpsGauge score={globalScore} grade={globalGrade} />
        </div>

        {/* Console Technique */}
        <div className="md:col-span-2 bg-slate-900 text-white p-8 rounded-3xl shadow-2xl relative overflow-hidden">
          <div className="absolute top-0 right-0 p-8 opacity-10">
              <CheckCircle size={120} />
          </div>
          <h2 className="text-xl font-bold mb-6 flex items-center gap-2">
            <div className="w-2 h-6 bg-blue-500 rounded-full"></div>
            Analyse d'Infrastructure
          </h2>
          <div className="grid grid-cols-2 gap-6 relative z-10">
            <div className="bg-slate-800/50 p-4 rounded-2xl border border-slate-700">
              <p className="text-slate-400 text-[10px] uppercase font-bold tracking-widest mb-1">Budget Mensuel</p>
              <p className="text-emerald-400 font-mono text-xl font-bold">{data?.total_cost || 0} €</p>
            </div>
            <div className="bg-slate-800/50 p-4 rounded-2xl border border-slate-700">
              <p className="text-slate-400 text-[10px] uppercase font-bold tracking-widest mb-1">Statut Score</p>
              <p className="text-blue-400 font-mono text-xl font-bold">{globalScore}%</p>
            </div>
          </div>
          <div className="mt-8">
            <p className="text-slate-400 text-sm leading-relaxed italic">
              Dashboard Architecte : Nader Setayesh. Données consolidées via Terraform & Python.
            </p>
          </div>
        </div>

        {/* SECTION : WASTE (Gaspillage) */}
        <div className="md:col-span-1 bg-white p-6 rounded-3xl shadow-sm border border-slate-100">
          <div className="flex items-center gap-2 mb-4 text-orange-600">
            <AlertTriangle size={20} />
            <h3 className="font-bold uppercase text-xs tracking-wider">Optimisation Coûts</h3>
          </div>
          <div className="space-y-3">
            {wasteList.length > 0 ? (
              wasteList.map((item: any, i: number) => (
                <div key={i} className="p-3 bg-orange-50 rounded-xl border border-orange-100 text-xs text-orange-800">
                  <div className="flex justify-between font-bold mb-1">
                    <span className="truncate mr-2">{item.res}</span>
                    <span className="text-red-600 shrink-0">{item.impact}</span>
                  </div>
                  <p className="opacity-80">{item.issue}</p>
                </div>
              ))
            ) : (
              <p className="text-slate-400 text-xs italic text-center py-4">Aucun gaspillage détecté.</p>
            )}
          </div>
        </div>

        {/* SECTION : TAGGING (Gouvernance) */}
        <div className="md:col-span-2 bg-white p-6 rounded-3xl shadow-sm border border-slate-100">
          <div className="flex items-center gap-2 mb-4 text-blue-600">
            <Tag size={20} />
            <h3 className="font-bold uppercase text-xs tracking-wider">Gouvernance & Tagging</h3>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {taggingList.length > 0 ? (
              taggingList.map((item: any, i: number) => (
                <div key={i} className="flex items-start gap-3 p-3 bg-slate-50 rounded-xl border border-slate-100 text-xs">
                  <ArrowRight size={14} className="text-blue-500 mt-0.5 shrink-0" />
                  <div>
                    <div className="flex justify-between w-full">
                        <p className="font-bold text-slate-800">{item.res}</p>
                        <span className="text-blue-600 font-bold ml-2">{item.impact}</span>
                    </div>
                    <p className="text-slate-500">{item.issue}</p>
                  </div>
                </div>
              ))
            ) : (
              <p className="text-slate-400 text-xs italic col-span-2 text-center py-4">Conformité des tags 100%.</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
