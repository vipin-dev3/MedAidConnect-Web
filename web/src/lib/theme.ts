export type ThemeMode = 'dark' | 'light';

export const THEME_STORAGE_KEY = 'mac_theme';

export function resolveTheme(stored?: string | null): ThemeMode {
  return stored === 'light' ? 'light' : 'dark';
}

export const THEME_INIT_SCRIPT = `(function(){try{var t=localStorage.getItem('${THEME_STORAGE_KEY}');var isLight=t==='light';document.documentElement.classList.toggle('dark',!isLight);document.documentElement.style.colorScheme=isLight?'light':'dark';}catch(e){document.documentElement.classList.add('dark');}})();`;
