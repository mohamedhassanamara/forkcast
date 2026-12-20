/**
 * Fallback for browsers without CSS scroll-driven animations: adds `.is-in`
 * to [data-reveal] elements as they enter the viewport, and marks the active
 * capture step. Does nothing when scroll timelines are supported or when the
 * visitor prefers reduced motion (the CSS then shows final states).
 */
const root = document.documentElement;
const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const scrollTimelines = typeof CSS !== 'undefined' && CSS.supports('animation-timeline: view()');

if (!reduced && !scrollTimelines && 'IntersectionObserver' in window) {
  root.classList.add('io');

  const reveal = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (e.isIntersecting) {
          e.target.classList.add('is-in');
          reveal.unobserve(e.target);
        }
      }
    },
    { rootMargin: '0px 0px -12% 0px', threshold: 0.15 },
  );
  document.querySelectorAll('[data-reveal], [data-stagger]').forEach((el) => reveal.observe(el));

  const capture = document.querySelector<HTMLElement>('[data-capture]');
  if (capture) {
    const steps = new IntersectionObserver(
      (entries) => {
        for (const e of entries) {
          if (e.isIntersecting) {
            const n = (e.target as HTMLElement).dataset['step'] ?? '1';
            capture.dataset['active'] = n;
          }
        }
      },
      { rootMargin: '-45% 0px -45% 0px' },
    );
    capture.querySelectorAll('[data-step]').forEach((el) => steps.observe(el));
  }
}
