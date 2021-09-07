<template>
  <v-row>
    
  </v-row>
</template>


<script>
  export default {

  async asyncData( {$auth, redirect } ) {
        await $auth.logout()
      }
  }

</script>