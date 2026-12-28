/**
 * 1. Recordings: play while on screen, pause otherwise, with a real button.
 * 2. Scenes: where CSS scroll timelines are missing, play each scene once when
 *    it arrives. With reduced motion, everything is simply in place.
 */
const reduced = window.matchMedia('(prefers-reduced-motion: reduce)');

for (const clip of document.querySelectorAll<HTMLElement>('[data-clip]')) {
  const video = clip.querySelector('video');
  const button = clip.querySelector('button');
  const text = clip.querySelector('[data-clip-text]');
  if (!video || !button || !text) continue;
  const label = video.getAttribute('aria-label') ?? '';
  video.controls = false;
  button.hidden = false;
  let stopped = reduced.matches;
  const show = () => {
    clip.classList.toggle('is-playing', !video.paused);
    const verb = video.paused ? 'Play' : 'Pause';
    text.textContent = verb;
    button.setAttribute('aria-label', `${verb}: ${label}`);
  };
  video.addEventListener('play', show);
  video.addEventListener('pause', show);
  button.addEventListener('click', () => {
    stopped = !video.paused;
    if (stopped) video.pause();
    else void video.play().catch(() => {});
  });
  new IntersectionObserver(
    ([e]) => {
      if (!e?.isIntersecting) video.pause();
      else if (!stopped) void video.play().catch(() => {});
    },
    { threshold: 0.5 },
  ).observe(video);
}

if (!reduced.matches && !CSS.supports('animation-timeline: view()')) {
  document.documentElement.classList.add('io');
  const seen = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (!e.isIntersecting) continue;
        e.target.classList.add('is-in');
        seen.unobserve(e.target);
      }
    },
    { rootMargin: '0px 0px -25% 0px', threshold: 0.1 },
  );
  document.querySelectorAll('[data-scene]').forEach((el) => seen.observe(el));
}
