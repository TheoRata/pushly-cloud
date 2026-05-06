<script setup lang="ts">
const { t } = useI18n()
useHead({ title: 'Starter' })
</script>

<template>
  <section class="mx-auto max-w-4xl px-6 py-16">
    <h1 class="text-4xl font-bold tracking-tight">{{ t('home.title') }}</h1>
    <p class="mt-4 text-lg text-neutral-600 dark:text-neutral-400">
      {{ t('home.subtitle') }}
    </p>
    <div class="mt-8">
      <UButton
        to="https://nuxt.com"
        target="_blank"
        rel="noopener"
        icon="i-heroicons-rocket-launch"
        size="lg"
      >
        {{ t('home.cta') }}
      </UButton>
    </div>
  </section>
</template>
