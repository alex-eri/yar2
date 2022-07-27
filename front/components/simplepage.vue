<template>
  <v-container
    :style="content.style"
    class="ma-0 pa-6 fill-height column"
    id="simplecontainer"
    fluid
  >
    <v-row class="align-self-start">
      <v-col>
        <h1 v-if="page.title[0] != ' '">{{ page.title }}</h1>
        <div class="ck-content" v-html="content.richtext" />
      </v-col>
    </v-row>

    <v-row
      class="d-flex flex-wrap justify-space-around align-center mt-12"
      flat
      tile
    >
      <v-col v-for="p in pages" :key="p.id" class="pa-8" flat
        ><NuxtLink class="text-decoration-none" :to="'/' + p.id">
          <center>
            <v-sheet
              rounded="xl"
              elevation="4"
              width="128"
              height="128"
              class="overflow-hidden d-flex align-center justify-center"
            >
              <v-img :src="p.icon" aspect-ratio="1" v-if="p.icon"> </v-img>

              <v-icon v-else x-large class="align-self-center"
                >mdi-file-document
              </v-icon>
            </v-sheet>

            <!--h3 class="mt-6 " style="text-shadow:1px 1px 2px white,-1px -1px 2px white,1px -1px 2px white,-1px 1px 2px white; color: #002070;">{{ p.title }}</h3-->
            <v-chip link class="mt-6 text-subtitle-1"> {{ p.title }}</v-chip>
          </center>
        </NuxtLink>
      </v-col>
    </v-row>
  </v-container>
</template>

<style>
#simplepagecontainer {
  min-height: 100%;
}
</style>


<script>
export default {
  props: ["page", "content"],
  data() {
    return {
      pages: [],
    };
  },
  async fetch() {
    var pages = [];
    for (var n of this.content.pages) {
      try {
        var p = await this.$axios.$get("/api/page/" + n);
        pages.push(p);
      } catch {
        console.log(`no page ${n}`);
      }
    }
    this.pages = pages;
  },
};
</script>