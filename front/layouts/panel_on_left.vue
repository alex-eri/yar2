<template>
  <v-app >

<v-navigation-drawer dark  app mini-variant mobile-breakpoint=0  touchless>
  <navigation />
    </v-navigation-drawer> 

      <v-main id="main-view" class="d-flex align-stretch" ref=main>
        <Nuxt fill-height class="ma-0 pa-0 container--fluid " ref=page />
    </v-main>


  </v-app>
</template>
