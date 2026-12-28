import type { APIRoute } from 'astro';
import { iconPng } from '../lib/brand-images';

export const GET: APIRoute = async () => new Response(await iconPng(64, true), { headers: { 'Content-Type': 'image/png' } });
