// Nuxt UI v4 theme config — neutral defaults.
// Override the named color scales below to match your brand.
// See ai_docs/prep_templates/03_generate_ui_theme.md for a prompt that
// generates a project-specific palette + decision matrix, then update
// app/assets/css/main.css with any HSL overrides for the chosen scale.
export default defineAppConfig({
  ui: {
    colors: {
      primary: 'indigo',
      neutral: 'zinc',
      success: 'emerald',
      warning: 'amber',
      error: 'red',
      info: 'blue',
    },
  },
})
