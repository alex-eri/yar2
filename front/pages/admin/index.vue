<template>

</template>



<script>
  export default {
  layout: 'admin',
  name: 'admin',
  data() {
      return {
        search: null,
      };
  },

  asyncData( {redirect}) {

    redirect({ name: 'admin-pages' })

      }
  }

</script>
