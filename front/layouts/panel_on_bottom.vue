<template>
  <v-app ref=app  >
      <v-main id="main-view" class="d-flex align-stretch" ref=main>
        <Nuxt fill-height class="ma-0 pa-0 container--fluid " ref=page />
    </v-main>

<v-bottom-navigation dark fixed app class="d-flex">

<navigation class="d-flex" />

</v-bottom-navigation>
  </v-app>
</template>
