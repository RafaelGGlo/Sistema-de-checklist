const { defineConfig } = require('eslint/config');
const expo = require('eslint-config-expo/flat');

module.exports = defineConfig([
  expo,
  { ignores: ['android/**', 'ios/**', 'apk/**', 'dist*/**', '.expo/**', '.ci-secrets/**'] },
  // O projeto não habilita React Compiler. Suas recomendações continuam visíveis,
  // sem tratar a análise conservadora de callbacks da câmera como erro de execução.
  { rules: { 'react-hooks/set-state-in-effect': 'warn', 'react-hooks/refs': 'warn' } },
]);
