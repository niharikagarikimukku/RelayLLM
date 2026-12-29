import { useEffect, useState } from 'react';
import { fetchStatus, type GatewayStatus } from '../api/status';
export default function App() {
  const [status, setStatus] = useState<GatewayStatus | null>(null);
  const [error, setError] = useState(false);
  const [refresh, setRefresh] = useState(0);
  useEffect(() => {
    let active = true;
    setError(false);
    setStatus(null);
    fetchStatus().then(data => { if (active) setStatus(data); })
      .catch(() => { if (active) setError(true); });
    return () => { active = false; };
  }, [refresh]);
  return <main className="min-h-screen bg-slate-950 text-slate-100 p-6 md:p-12">
    <div className="max-w-4xl mx-auto">
      <p className="text-xs tracking-widest text-cyan-400 uppercase">Gateway workspace</p>
      <h1 className="text-4xl font-semibold mt-3">RelayLLM</h1>
      <p className="text-slate-400 mt-2">Intelligent LLM gateway · Project foundation</p>
      <section className="mt-10 border border-slate-800 rounded-xl p-6 bg-slate-900">
        <h2 className="text-xl font-medium">Backend connection</h2>
        <p className="mt-3 text-slate-300" role="status">{error ? 'Backend unavailable' : status ? status.application + ' is responding · ' + status.phase : 'Connecting…'}</p>
        <button className="mt-5 rounded bg-cyan-700 px-4 py-2 hover:bg-cyan-600" onClick={() => setRefresh(n => n + 1)}>Refresh status</button>
      </section>
    </div>
  </main>;
}

