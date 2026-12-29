import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}'], theme: { extend: { colors: { ink:'#201e1a', paper:'#f6f3ed', gold:'#aa8b55' }, fontFamily: { serif:['Georgia','serif'] } } }, plugins: [] } satisfies Config;
