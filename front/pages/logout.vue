<template>
  <v-row>
    <v-col>
      <v-alert>До встречи!</v-alert>
    </v-col>
  </v-row>
</template>


<script>
export default {
  async asyncData({ $auth, redirect }) {
    await $auth.logout();
    redirect('/admin/')
  },
  methods: {
  }
};
</script>