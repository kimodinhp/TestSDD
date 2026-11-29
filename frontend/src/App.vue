<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { fetchHealth } from './api/health'

const status = ref('CHECKING')
const detail = ref('')

onMounted(async () => {
  try {
    const payload = await fetchHealth()
    status.value = payload.status
    detail.value = [payload.app, payload.version].filter(Boolean).join(' ')
  } catch (error) {
    status.value = 'DOWN'
    detail.value = error instanceof Error ? error.message : String(error)
  }
})
</script>

<template>
  <main>
    <h1>TestSDD</h1>
    <p>Backend status: <strong data-testid="health-status">{{ status }}</strong></p>
    <p v-if="detail" class="detail">{{ detail }}</p>
  </main>
</template>

<style>
body {
  font-family: system-ui, sans-serif;
  margin: 2rem;
}
</style>
