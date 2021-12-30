<template>
  <v-app ref="app">
    <LazyScreensaver />
    <v-navigation-drawer app right permanent width="27rem" v-if="hascart">
      <v-row class="fill-height" no-gutters>
        <v-col class="grow">
          <Cart layout="column" />
        </v-col>
        <v-navigation-drawer
          dark
          permanent
          mini-variant
          touchless
          mobile-breakpoint="0"
        >
          <navigation />
        </v-navigation-drawer>
      </v-row>
    </v-navigation-drawer>

    <v-navigation-drawer
      app
      right
      permanent
      dark
      mini-variant
      mobile-breakpoint="0"
      touchless
      v-else
    >
      <v-row class="fill-height" no-gutters>
        <v-navigation-drawer
          dark
          permanent
          mini-variant
          touchless
          mobile-breakpoint="0"
        >
          <navigation />
        </v-navigation-drawer>
      </v-row>
    </v-navigation-drawer>

    <v-main id="main-view" class="d-flex align-stretch" ref="main">
      <Nuxt class="ma-0 pa-0 container--fluid fill-height" ref="page" />
    </v-main>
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
