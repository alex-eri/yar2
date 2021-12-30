<template>
  <v-container class="indexcontainer ma-0 pa-0 fill-height" fluid>
    <v-row v-if="nopage" class="ma-6">
      <v-col>
        <h1>Домашняя страница не установленна</h1>
        <NuxtLink to="/admin/frame"> Панель управления </NuxtLink>
      </v-col>
    </v-row>
    <loading v-else />
  </v-container>
</template>


<script>
import loading from "../components/loading.vue";
export default {
  components: { loading },
  name: "index",

  layout({ store }) {
    console.log(store.state.frame.frame);
    return store.state.frame.frame.layout || "panel_on_bottom";
  },

  data() {
    return {
      nopage: false,
    };
  },

  fetch() {
    let frame = this.$store.state.frame.frame;
    if (frame.page_home) {
      this.$router.replace({ name: "page", params: { page: frame.page_home } });
    } else {
      this.nopage = true;
    }
    return this.$store.state.frame.frame;
  },

  /*async asyncData( {store, $axios, redirect, $vuetify } ) {

        var frame = await $axios.$get('/api/frame/1')
        if (frame && frame.page_home) {
          redirect({ name: 'page', params: { page: frame.page_home } })
        } else {
          redirect({ name: 'page', params: { page: 1 } })
        }
      }*/
};
</script>
