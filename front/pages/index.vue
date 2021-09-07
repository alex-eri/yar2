<template>
  <v-container class="indexcontainer ma-0 pa-0" fluid fill-height >
    <NuxtLink to="/admin/frame">
      &nbsp;
    </NuxtLink>
    <loading />
    <h1 v-if="nopage"> Домашняя страница не установленна </h1>
  </v-container>
</template>


<script>
import loading from '../components/loading.vue'
  export default {
  components: { loading },
  name: 'index',

    data() {
      return {

        nopage: false

      }},

  async fetch() {


        var frame = await this.$axios.$get('/api/frame/1')
        if (frame && frame.page_home) {
          window.open(window.location.origin + '/' + frame.page_home, '_self' )
          //this.$router.push({ name: 'page', params: { page: frame.page_home } })
        } else {
          this.nopage = true
          //window.open(window.location.origin + '/1', '_self' )
          //this.$router.push({ name: 'page', params: { page: 1 } })
        }

  },


  /*async asyncData( {store, $axios, redirect, $vuetify } ) {

        var frame = await $axios.$get('/api/frame/1')
        if (frame && frame.page_home) {
          redirect({ name: 'page', params: { page: frame.page_home } })
        } else {
          redirect({ name: 'page', params: { page: 1 } })
        }
      }*/
  }

</script>
