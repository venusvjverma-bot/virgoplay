import { useState } from 'react';
import { useSearchParams, useNavigate } from 'react-router-dom';
import { AlertCircle, CheckCircle } from 'lucide-react';
import { supabaseUrl } from '../../lib/supabase';
import { useClientAuth } from '../../context/ClientAuthContext';



export default function ClientVerifyPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const { setClientId } = useClientAuth();

  const initialEmail = searchParams.get('email') ?? '';
  const mode = searchParams.get('mode') === 'signin' ? 'signin' : 'signup';
  const isSignIn = mode === 'signin';
  const returnTo = searchParams.get('return_to');

  const [email, setEmail]     = useState(initialEmail);
  const [code, setCode]       = useState('');
  const [error, setError]     = useState('');
  const [verified, setVerified] = useState(false);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setLoading(true); setError('');

    try {
      const response = await fetch(`${supabaseUrl}/functions/v1/client-verify`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${import.meta.env.VITE_SUPABASE_ANON_KEY}`,
        },
        body: JSON.stringify({ email, code, mode }),
      });

      const data = await response.json();
      if (!response.ok || data.error) {
        throw new Error(data.error ?? `Request failed (${response.status})`);
      }

      if (data.client_id) {
        await setClientId(data.client_id, data.session_token);
      }
      setVerified(true);
      setTimeout(() => navigate(returnTo || '/client-welcome'), 1500);
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col">
      {/* Top bar — banner header */}
      <header className="vp-header-banner vp-header sticky top-0 z-30 border-b border-indigo-400/20">
        <img src="/client-header-banner.png" alt="VirgoPlay" />
      </header>

      {/* Main area */}
      <main className="flex-1 flex flex-col items-center px-5 py-12">
        <div className="w-full max-w-md relative z-10">
          {/* 3D ID Card — stationary, no entrance animation */}
          <div className="id-card-scene id-card-static">
            <div className="id-card-thread" aria-hidden="true">
              <svg className="id-card-thread-svg" viewBox="0 0 8 400" preserveAspectRatio="none" focusable="false" xmlns="http://www.w3.org/2000/svg">
                <defs>
                  <linearGradient id="id-thread-core" x1="0" y1="0" x2="1" y2="0">
                    <stop offset="0" stopColor="#242424" />
                    <stop offset="0.28" stopColor="#777" />
                    <stop offset="0.5" stopColor="#d0d0d0" />
                    <stop offset="0.72" stopColor="#555" />
                    <stop offset="1" stopColor="#202020" />
                  </linearGradient>
                  <pattern id="id-thread-twist" width="4" height="8" patternUnits="userSpaceOnUse">
                    <path d="M-2 2 Q0 0 2 2 T6 2 M-2 6 Q0 8 2 6 T6 6" fill="none" stroke="#171717" strokeWidth="0.65" opacity="0.72" />
                    <path d="M-2 2 Q0 0 2 2 T6 2" fill="none" stroke="#f0f0f0" strokeWidth="0.35" opacity="0.65" />
                  </pattern>
                </defs>
                <path d="M4 0 C3.4 48 4.7 86 3.8 126 S4.4 205 3.7 246 S4.5 330 4 400" stroke="url(#id-thread-core)" strokeWidth="3.2" fill="none" />
                <path d="M4 0 C3.4 48 4.7 86 3.8 126 S4.4 205 3.7 246 S4.5 330 4 400" stroke="url(#id-thread-twist)" strokeWidth="2.6" fill="none" />
                <path d="M3.3 0 C2.8 48 4.1 86 3.2 126 S3.8 205 3.1 246 S3.9 330 3.4 400" stroke="#fff" strokeWidth="0.35" opacity="0.42" fill="none" />
              </svg>
            </div>
            <div className="id-card-wrapper">
              <div className="id-card-3d p-6">
                <div className="id-card-hole" />
                {/* Heading inside the card */}
                <div className="text-center mb-6">
                  <h1 className="text-2xl font-bold text-slate-800 tracking-tight">
                    {isSignIn ? 'Sign in' : 'Verify your email'}
                  </h1>
                  <p className="text-sm text-slate-400 mt-1">
                    Enter the 6-digit code we sent to your email.
                  </p>
                </div>

                {verified ? (
                  <div className="flex items-start gap-2.5 p-3.5 rounded-xl bg-emerald-50 border border-emerald-200/60 text-emerald-600 text-sm">
                    <CheckCircle className="w-4 h-4 flex-shrink-0 mt-0.5" />
                    {isSignIn ? 'Signed in successfully. Redirecting...' : 'Email verified successfully. Redirecting...'}
                  </div>
                ) : (
                  <>
                    {error && (
                      <div className="flex items-start gap-2.5 p-3.5 rounded-xl bg-rose-50 border border-rose-200/60 text-rose-600 text-sm mb-5">
                        <AlertCircle className="w-4 h-4 flex-shrink-0 mt-0.5" />
                        {error}
                      </div>
                    )}

                    <form onSubmit={handleSubmit} className="space-y-4">
                      <div>
                        <label className="block text-xs font-medium text-slate-400 mb-1.5">Email address</label>
                        <input
                          type="email"
                          required
                          className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 bg-slate-50 text-sm text-slate-700 placeholder-slate-300 focus:outline-none focus:border-violet-400 focus:ring-2 focus:ring-violet-100 transition-all"
                          placeholder="you@example.com"
                          value={email}
                          onChange={e => { setEmail(e.target.value); setError(''); }}
                        />
                      </div>

                      <div>
                        <label className="block text-xs font-medium text-slate-400 mb-1.5">Verification code</label>
                        <input
                          type="text"
                          required
                          maxLength={6}
                          inputMode="numeric"
                          pattern="[0-9]{6}"
                          className="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 bg-slate-50 text-sm text-slate-700 placeholder-slate-300 focus:outline-none focus:border-violet-400 focus:ring-2 focus:ring-violet-100 transition-all text-center text-2xl tracking-widest font-mono"
                          placeholder="000000"
                          value={code}
                          onChange={e => { setCode(e.target.value.replace(/\D/g, '').slice(0, 6)); setError(''); }}
                        />
                      </div>

                      <button
                        type="submit"
                        disabled={loading}
                        className="w-full py-3 rounded-xl bg-gradient-to-r from-violet-500 to-indigo-500 text-white text-sm font-semibold shadow-sm hover:shadow-md hover:from-violet-600 hover:to-indigo-600 transition-all disabled:opacity-50 mt-2"
                      >
                        {loading ? 'Verifying...' : isSignIn ? 'Sign in' : 'Verify email'}
                      </button>
                    </form>

                    <p className="text-center text-sm text-slate-400 mt-5">
                      Didn't get a code?{' '}
                      <button
                        onClick={() => navigate(`/client-signup${isSignIn ? '?mode=signin' : ''}${returnTo ? `${isSignIn ? '&' : '?'}return_to=${encodeURIComponent(returnTo)}` : ''}`)}
                        className="text-violet-600 hover:text-violet-700 font-medium transition-colors"
                      >
                        Resend
                      </button>
                    </p>
                  </>
                )}
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
}
