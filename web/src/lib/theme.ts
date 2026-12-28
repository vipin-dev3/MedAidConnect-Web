export type ThemeMode = 'dark' | 'light';

export const THEME_STORAGE_KEY = 'mac_theme';

export function resolveTheme(stored?: string | null): ThemeMode {
  return stored === 'dark' ? 'dark' : 'light';
}

export const THEME_INIT_SCRIPT = `(function(){try{var t=localStorage.getItem('${THEME_STORAGE_KEY}');var isDark=t==='dark';document.documentElement.classList.toggle('dark',isDark);document.documentElement.style.colorScheme=isDark?'dark':'light';}catch(e){document.documentElement.classList.remove('dark');document.documentElement.style.colorScheme='light';}})();`;
