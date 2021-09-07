<template>

<v-carousel interval=30000 cycle touch height="100%" hide-delimiters >

    <v-carousel-item
     v-for="i in content.urls"
			:key="i.id"
            :src="i.url"   
    >

            <template slot="placeholder">
                <center><loading /></center>
            </template>


        </v-carousel-item>
  </v-carousel>


</template>
<!--

<v-container class="d-flex flex-wrap " fill-height>
    <v-card v-for="i in content.urls"
			:key="i.id"  tile elevation="4" class="mr-4 mb-4" :width="zoom" >
        <v-img
            :src="i.url"
            contain
        >
            <template slot="placeholder">
                <center><loading /></center>
            </template>
        </v-img>
    </v-card>

</v-container>
-->


<script>



  export default {

    props: ['page','content'],
    data () {
      return {
        zoom: 'calc(100% - 0px)'
      }
    },
    fetch() {
    },
    methods:{

    }

  }
</script>