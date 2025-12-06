'use client';

/* eslint-disable import/no-unresolved */
/* eslint-disable @typescript-eslint/no-unsafe-assignment */
/* eslint-disable @typescript-eslint/no-unsafe-call */
import { useEffect, useRef } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';

export default function IntroPage() {
  const router = useRouter();
  const titleRef = useRef<HTMLHeadingElement | null>(null);
  const subtitleRef = useRef<HTMLParagraphElement | null>(null);
  const pillRef = useRef<HTMLDivElement | null>(null);
  const shellRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (!titleRef.current) return undefined;

    const titleAnimation = titleRef.current.animate(
      [
        { transform: 'translateY(0) rotate(0deg)' },
        { transform: 'translateY(-18px) rotate(-6deg)' },
        { transform: 'translateY(0) rotate(0deg)' },
      ],
      { duration: 1600, iterations: Infinity, easing: 'ease-in-out', delay: 80 },
    );

    return () => titleAnimation.cancel();
  }, []);

  useEffect(() => {
    if (!subtitleRef.current) return undefined;

    const fadeIn = subtitleRef.current.animate(
      [
        { opacity: 0, transform: 'translateY(12px)' },
        { opacity: 1, transform: 'translateY(0)' },
      ],
      { duration: 640, easing: 'ease-out', delay: 120, fill: 'forwards' },
    );

    return () => fadeIn.cancel();
  }, []);

  useEffect(() => {
    if (!pillRef.current) return undefined;

    const bounce = pillRef.current.animate(
      [
        { transform: 'translateY(0) scale(1)' },
        { transform: 'translateY(-14px) scale(1.04)' },
        { transform: 'translateY(0) scale(1)' },
      ],
      { duration: 820, iterations: Infinity, easing: 'ease-out', delay: 120 },
    );

    return () => bounce.cancel();
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      if (!shellRef.current) {
        router.replace('/dashboard');
        return;
      }
      const exit = shellRef.current.animate(
        [
          { opacity: 1, transform: 'translateY(0)' },
          { opacity: 0, transform: 'translateY(-12px)' },
        ],
        { duration: 200, easing: 'ease-in-out', fill: 'forwards' },
      );
      exit.finished.then(() => router.replace('/dashboard')).catch(() => {
        router.replace('/dashboard');
      });
    }, 4000);

    return () => window.clearTimeout(timer);
  }, [router]);

  return (
    <div ref={shellRef} style={styles.page}>
      <div style={styles.backdrop} />
      <div style={styles.card}>
        <span ref={pillRef} style={styles.tag}>HOMIGOE ADMIN</span>
        <h2 ref={titleRef} style={styles.title}>
          Decrypt Intro
        </h2>
        <p ref={subtitleRef} style={styles.subtitle}>
          Smooth, looping hero animation for the new admin intro. Your teams land on a
          focused, animated greeting before flowing into the dashboard.
        </p>
        <div style={styles.actions}>
          <Link href="/dashboard" style={styles.primaryAction}>
            Enter dashboard
          </Link>
          <Link href="/login" style={styles.secondaryAction}>
            Switch account
          </Link>
        </div>
        <p style={styles.hint}>Auto-forwarding to dashboard shortly.</p>
      </div>
      <div style={styles.glowTop} />
      <div style={styles.glowBottom} />
    </div>
  );
}

const styles: Record<string, React.CSSProperties> = {
  page: {
    minHeight: '100vh',
    display: 'grid',
    placeItems: 'center',
    background: 'radial-gradient(circle at 25% 20%, rgba(73,169,255,0.16), transparent 40%), linear-gradient(140deg, #050915 0%, #0a1021 45%, #0d1a36 100%)',
    color: '#e6eeff',
    padding: '48px 20px',
    overflow: 'hidden',
    position: 'relative',
    isolation: 'isolate',
  },
  backdrop: {
    position: 'absolute',
    inset: 0,
    backdropFilter: 'blur(6px)',
    opacity: 0.8,
    zIndex: 0,
  },
  card: {
    position: 'relative',
    zIndex: 1,
    maxWidth: 720,
    width: '100%',
    background: 'rgba(255,255,255,0.03)',
    border: '1px solid rgba(255,255,255,0.08)',
    borderRadius: 28,
    padding: '40px 36px',
    boxShadow:
      '0 24px 90px rgba(10,16,33,0.55), inset 0 1px 0 rgba(255,255,255,0.08)',
    backdropFilter: 'blur(12px)',
  },
  tag: {
    display: 'inline-flex',
    alignItems: 'center',
    gap: 8,
    padding: '8px 14px',
    borderRadius: 999,
    border: '1px solid rgba(73,169,255,0.4)',
    background: 'rgba(73,169,255,0.08)',
    color: '#9bccff',
    letterSpacing: '0.14em',
    fontSize: 12,
    fontWeight: 600,
    textTransform: 'uppercase',
  },
  title: {
    margin: '22px 0 10px',
    fontSize: 'clamp(32px, 6vw, 56px)',
    lineHeight: 1.05,
    letterSpacing: '0.08em',
    fontWeight: 800,
    textShadow: '0 14px 50px rgba(22, 114, 255, 0.25)',
  },
  subtitle: {
    margin: '0 0 24px',
    fontSize: 16,
    lineHeight: 1.6,
    maxWidth: 620,
    color: 'rgba(230,238,255,0.78)',
  },
  actions: {
    display: 'flex',
    gap: 14,
    flexWrap: 'wrap',
  },
  primaryAction: {
    display: 'inline-flex',
    alignItems: 'center',
    justifyContent: 'center',
    padding: '12px 18px',
    borderRadius: 14,
    background:
      'linear-gradient(120deg, #49a9ff 0%, #3188ff 45%, #1c5bd8 100%)',
    color: '#0a0f1f',
    fontWeight: 700,
    textDecoration: 'none',
    boxShadow: '0 12px 30px rgba(73,169,255,0.35)',
    transition: 'transform 200ms ease, box-shadow 200ms ease',
  },
  secondaryAction: {
    display: 'inline-flex',
    alignItems: 'center',
    justifyContent: 'center',
    padding: '12px 18px',
    borderRadius: 14,
    border: '1px solid rgba(255,255,255,0.2)',
    color: '#d7e4ff',
    textDecoration: 'none',
    fontWeight: 600,
    transition: 'transform 200ms ease, border-color 200ms ease',
  },
  hint: {
    marginTop: 10,
    fontSize: 13,
    color: 'rgba(230,238,255,0.58)',
  },
  glowTop: {
    position: 'absolute',
    width: 360,
    height: 360,
    borderRadius: '50%',
    top: -120,
    right: -80,
    background: 'radial-gradient(circle, rgba(73,169,255,0.24), transparent 60%)',
    zIndex: 0,
    filter: 'blur(12px)',
  },
  glowBottom: {
    position: 'absolute',
    width: 420,
    height: 420,
    borderRadius: '50%',
    bottom: -160,
    left: -120,
    background: 'radial-gradient(circle, rgba(40,220,190,0.16), transparent 58%)',
    zIndex: 0,
    filter: 'blur(16px)',
  },
};
