<template>
  <v-carousel
    :interval="30000"
    :cycle="!touched"
    :touchless="zoom"
    height="100%"
    hide-delimiters
    v-model="current"
  >
    <v-window-item v-for="i in content.urls" :key="i.id">
      <template>
        <pinch-zoom
          ref="pinch"
          style="height: 100%; width: 100%"
          :limitZoom="4"
          :limitPan="true"
          @zoom-changed="onZoom"
        >
          <v-img
            :src="i.url"
            class="galleryimg"
            @click="setTouched"
            @mousedown="setTouched"
          ></v-img>
        </pinch-zoom>
      </template>

      <template slot="placeholder">
        <center><loading /></center>
      </template>
    </v-window-item>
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
  props: ["page", "content"],
  data() {
    return {
      touched: false,
      zoom: false,
      current: 0,
    };
  },




  fetch() {},

  methods: {
    onZoom(value) {
      this.zoom = value
    },
    setTouched() {
      if (this.touched) {
        clearTimeout(this.touched);
      }
      this.touched = setTimeout(() => {
        this.touched = false;
      }, 20000);
    },
  },
  mounted() {},
};
</script>