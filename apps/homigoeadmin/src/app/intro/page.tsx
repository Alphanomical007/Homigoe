'use client';

/* eslint-disable import/no-unresolved */
/* eslint-disable @typescript-eslint/no-unsafe-assignment */
/* eslint-disable @typescript-eslint/no-unsafe-call */
import { useEffect, useRef } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { animate, stagger, splitText } from 'https://esm.sh/animejs';

export default function IntroPage() {
  const router = useRouter();
  const titleRef = useRef<HTMLHeadingElement | null>(null);
  const subtitleRef = useRef<HTMLParagraphElement | null>(null);
  const pillRef = useRef<HTMLDivElement | null>(null);
  const shellRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (!titleRef.current) {
      return undefined;
    }

    const { chars, revert } = splitText(titleRef.current, {
      words: false,
      chars: true,
    });

    const wobble = animate(chars, {
      y: [
        { to: '-2.75rem', ease: 'outExpo', duration: 600 },
        { to: 0, ease: 'outBounce', duration: 800, delay: 100 },
      ],
      rotate: {
        from: '-1turn',
        delay: 0,
      },
      delay: stagger(50),
      ease: 'inOutCirc',
      loopDelay: 1000,
      loop: true,
    });

    return () => {
      // anime.js animate returns a Web Animation instance; cancel to clean up.
      wobble?.cancel?.();
      wobble?.pause?.();
      revert?.();
    };
  }, []);

  useEffect(() => {
    if (!subtitleRef.current) {
      return undefined;
    }

    const fadeIn = animate(subtitleRef.current, {
      opacity: [0, 1],
      y: [12, 0],
      duration: 640,
      ease: 'outCubic',
      delay: 120,
      autoplay: true,
    });

    return () => {
      fadeIn?.cancel?.();
    };
  }, []);

  useEffect(() => {
    if (!pillRef.current) {
      return undefined;
    }

    const bounce = animate(pillRef.current, {
      translateY: [
        { value: -18, duration: 420, easing: 'easeOutCubic' },
        { value: 0, duration: 520, easing: 'easeOutBounce' },
      ],
      scale: [
        { value: 1.04, duration: 280, easing: 'easeOutQuad' },
        { value: 1, duration: 340, easing: 'easeOutBack' },
      ],
      loop: true,
      loopDelay: 900,
      delay: 120,
      direction: 'normal',
    });

    return () => bounce?.pause?.();
  }, []);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      if (!shellRef.current) {
        router.replace('/dashboard');
        return;
      }
      const exit = animate(shellRef.current, {
        opacity: [1, 0],
        translateY: [0, -12],
        duration: 200,
        easing: 'easeInOutCubic',
      });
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
