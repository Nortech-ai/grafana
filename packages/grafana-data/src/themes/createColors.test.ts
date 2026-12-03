import { createColors } from './createColors';

describe('createColors', () => {
  it('Should enrich colors', () => {
    const palette = createColors({});
    expect(palette.primary.name).toBe('primary');
  });

  it('Should allow overrides', () => {
    const palette = createColors({
      primary: {
        main: '#FF0000',
      },
    });
    expect(palette.primary.main).toBe('#FF0000');
  });

  it('uses the configured palette for the light and dark page backgrounds and semantic colors', async () => {
    Object.defineProperty(window, 'nortechCustomization', {
      configurable: true,
      value: {
        backgroundColor: '#dddddd',
        backgroundColorDark: '#111111',
        fontColor: '#222222',
        fontColorDark: '#eeeeee',
        primaryColor: '#12ab34',
        primaryColorDark: '#56cd78',
        warnColor: '#ff8800',
        warnColorDark: '#ff4400',
      },
    });

    try {
      await jest.isolateModulesAsync(async () => {
        const { createColors } = await import('./createColors');
        const light = createColors({ mode: 'light' });
        const dark = createColors({ mode: 'dark' });

        expect(light.background).toMatchObject({ canvas: '#dddddd', page: '#eaeaea', primary: '#eaeaea' });
        expect(dark.background).toMatchObject({ canvas: '#111111', page: '#1e1e1e', primary: '#1e1e1e' });
        expect(light.text.primary).toContain('34, 34, 34');
        expect(dark.text.primary).toBe('rgb(238, 238, 238)');
        expect(light.success.main).toBe('#12ab34');
        expect(dark.success.main).toBe('#56cd78');
        expect(light.warning.main).toBe('#ff8800');
        expect(dark.warning.main).toBe('#ff4400');
      });
    } finally {
      delete window.nortechCustomization;
    }
  });
});
