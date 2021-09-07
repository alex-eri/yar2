<template>
  <v-app >
      <v-main id="main-view" class="d-flex align-stretch" ref=main>
        <Nuxt fill-height class="ma-0 pa-0 container--fluid " ref=page />
    </v-main>

<v-navigation-drawer right dark app mini-variant touchless mobile-breakpoint=0>
  <navigation />
    </v-navigation-drawer> 
  </v-app>
</template>



