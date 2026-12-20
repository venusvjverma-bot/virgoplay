import { Navigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function ProtectedRoute({
  children,
  requireAdmin = false,
  requireVerified = false,
}: {
  children: React.ReactNode;
  requireAdmin?: boolean;
  requireVerified?: boolean;
}) {
  const { session, creator, loading } = useAuth();

  console.log('[ProtectedRoute] loading=', loading, 'session=', !!session, 'creator=', creator ? `@${creator.username}` : 'null');

  if (loading) {
    return (
      <div className="min-h-screen bg-surface-950 flex items-center justify-center">
        <div className="w-8 h-8 border-2 border-primary-500 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  if (!session) return <Navigate to="/login" replace />;
  if (requireAdmin && creator?.role !== 'admin') return <Navigate to="/dashboard" replace />;
  if (!requireAdmin && creator?.role === 'admin') return <Navigate to="/admin" replace />;

  // Same verification gate the dashboard uses: approved status or super admin.
  // Pending/rejected creators land here only on /character-studio routes, so
  // redirect to the dashboard which shows the verification tab.
  if (requireVerified && !creator?.is_super_admin && creator?.verification_status !== 'approved') {
    return <Navigate to="/dashboard" replace />;
  }

  return <>{children}</>;
}
