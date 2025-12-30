import React from 'react';
import { ShieldCheck, AlertTriangle } from 'lucide-react';

interface GaugeProps {
  score: number;
  grade: string;
}

export const FinOpsGauge = ({ score, grade }: GaugeProps) => {
  const getColor = (s: number) => {
    if (s < 50) return 'text-red-500';
    if (s < 80) return 'text-orange-500';
    return 'text-green-500';
  };

  const colorClass = getColor(score);
  const strokeDashoffset = 364.4 - (364.4 * (score || 0)) / 100;

  return (
    <div className="flex flex-col items-center p-6 bg-white rounded-xl shadow-lg border border-gray-100">
      <div className="relative flex items-center justify-center">
        <svg className="w-32 h-32">
          <circle cx="64" cy="64" r="58" fill="transparent" stroke="#e2e8f0" strokeWidth="8" />
          <circle
            cx="64" cy="64" r="58" fill="transparent" stroke="currentColor"
            strokeWidth="8" strokeDasharray="364.4"
            style={{ strokeDashoffset, transition: 'stroke-dashoffset 1s ease-out' }}
            strokeLinecap="round" className={colorClass}
          />
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          <span className={`text-3xl font-bold ${colorClass}`}>{score}</span>
          <span className="text-xs text-gray-400 uppercase font-semibold">Score</span>
        </div>
      </div>
      <div className="mt-4 flex items-center gap-2">
        {score < 50 ? <AlertTriangle className="text-red-500" /> : <ShieldCheck className="text-green-500" />}
        <span className="text-lg font-medium text-gray-700">Grade : {grade}</span>
      </div>
    </div>
  );
};
