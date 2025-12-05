'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';

export default function Home() {
  const router = useRouter();

  useEffect(() => {
    // Default landing goes through the animated intro first
    router.replace('/intro');
  }, [router]);

  return (
    <div style={{
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      height: '100vh',
      fontFamily: 'Inter, system-ui, sans-serif',
      color: '#e6eeff',
      background: '#050915'
    }}>
      <p>Loading intro...</p>
    </div>
  );
}
