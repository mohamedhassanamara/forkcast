/**
 * Deterministic demo data for the engine chart, generated at build time:
 * 60 days of noisy weigh-ins (seeded PRNG) and an exponentially smoothed
 * trend, like the app's trend line. Illustrative only, not anyone's data.
 */
function mulberry32(seed: number) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export interface ChartGeometry {
  width: number;
  height: number;
  dots: { x: number; y: number }[];
  trend: string;
  gridY: { y: number; label: string }[];
  plateauX: [number, number];
}

export function weightChart(width = 640, height = 280, days = 60): ChartGeometry {
  const rand = mulberry32(20261220);
  const gauss = () => {
    const u = Math.max(rand(), 1e-9);
    const v = rand();
    return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v);
  };
  // Underlying weight: steady loss, a two-week plateau, then movement again.
  const truth: number[] = [];
  let w = 84;
  for (let d = 0; d < days; d++) {
    const rate = d >= 30 && d < 44 ? 0 : -0.06;
    w += rate;
    truth.push(w);
  }
  const readings = truth.map((t, d) => ({ d, kg: t + gauss() * 0.45 + (d % 7 === 6 ? 0.35 : 0) }));
  const trend: number[] = [];
  let ema = readings[0]!.kg;
  for (const r of readings) {
    ema = ema + 0.1 * (r.kg - ema);
    trend.push(ema);
  }

  const pad = { l: 44, r: 12, t: 16, b: 24 };
  const all = readings.map((r) => r.kg);
  const lo = Math.floor(Math.min(...all) - 0.3);
  const hi = Math.ceil(Math.max(...all) + 0.3);
  const x = (d: number) => pad.l + (d / (days - 1)) * (width - pad.l - pad.r);
  const y = (kg: number) => pad.t + ((hi - kg) / (hi - lo)) * (height - pad.t - pad.b);
  const r1 = (n: number) => Math.round(n * 10) / 10;

  const gridY: { y: number; label: string }[] = [];
  for (let kg = lo; kg <= hi; kg += 1) gridY.push({ y: r1(y(kg)), label: `${kg}` });

  return {
    width,
    height,
    dots: readings.map((r) => ({ x: r1(x(r.d)), y: r1(y(r.kg)) })),
    trend: trend.map((kg, d) => `${d === 0 ? 'M' : 'L'}${r1(x(d))} ${r1(y(kg))}`).join(' '),
    gridY,
    plateauX: [r1(x(30)), r1(x(44))],
  };
}
