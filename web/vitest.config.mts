import { defineConfig } from 'vitest/config'

export default defineConfig({
  test: {
    projects: [
      {
        extends: './wjc/vite.config.mts',
        root: './wjc',
        test: {
          name: 'wjc',
          environment: 'jsdom',
          css: true,
          server: {
            deps: { inline: ['element-plus', '@element-plus/icons-vue'] },
          },
          setupFiles: ['../test/setup.ts'],
          include: [
            '../test/**/*.test.ts',
            'test/**/*.test.ts',
            '../shared/**/*.test.ts',
          ],
        },
      },
      {
        extends: './wjs/vite.config.mts',
        root: './wjs',
        test: {
          name: 'wjs',
          environment: 'jsdom',
          css: true,
          server: {
            deps: { inline: ['element-plus', '@element-plus/icons-vue'] },
          },
          setupFiles: ['../test/setup.ts'],
          include: ['test/**/*.test.ts'],
        },
      },
    ],
  },
})
