/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{vue,js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        line: {
          green: '#06C755',
          dark:  '#303D41'
        }
      }
    }
  },
  plugins: []
}
