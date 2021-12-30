<template>
  <v-app ref="app">
    <LazyScreensaver />

    <v-navigation-drawer dark app mini-variant mobile-breakpoint="0" touchless>
      <navigation />
    </v-navigation-drawer>

    <v-main id="main-view" class="d-flex align-stretch" ref="main">
      <Nuxt class="ma-0 pa-0 container--fluid fill-height" ref="page" />
    </v-main>

    <v-navigation-drawer app right permanent width="25rem" v-if="hascart">
      <Cart layout="column" />
    </v-navigation-drawer>
  </v-app>
</template>


<script>
export default {
  computed: {
    hascart() {
      return this.$store.state.shop.cart.length;
    },
  },
};
</script>
