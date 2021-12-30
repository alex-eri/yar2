<template>
  <v-app ref="app">
    <LazyScreensaver/>
    <v-main id="main-view" class="d-flex align-stretch" ref="main">
      <Nuxt class="ma-0 pa-0 container--fluid fill-height" ref="page" />
    </v-main>

    <v-footer id="cart" app padless class="pt-1" height="200px" v-if="hascart">
      <Cart layout="" />
    </v-footer>
    <v-bottom-navigation dark fixed app class="d-flex">
      <Navigation class="d-flex" />
    </v-bottom-navigation>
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
