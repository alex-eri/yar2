<template>
  <v-container :id="'page' + page.id" class="pagecontainer ma-0 pa-0" fluid>
    <LazySimplepage
      v-if="simplepage"
      :page="page"
      :content="simplepage"
      ref="simplepage"
    />
    <LazyPdfpage v-if="pdfpage" :page="page" :content="pdfpage" ref="pdfpage" />
    <LazyIframepage
      v-if="iframepage"
      :page="page"
      :content="iframepage"
      ref="iframepage"
    />
    <LazyGallerypage
      v-if="gallerypage"
      :page="page"
      :content="gallerypage"
      ref="gallerypage"
    />
    <LazyVideopage
      v-if="videopage"
      :page="page"
      :content="videopage"
      ref="videopage"
    />
    <LazyCoronaqr v-if="page.type == 'coronaqr'" :page="page" ref="coronaqr" />

    <div v-if="nopage">
      <h1 class="ma-2 text-h1">
        404<span class="text-body-1">(page{{ id }})</span>
      </h1>
      <hr />
      <h1 style="float: right" class="ma-2 text-h2">FS:Line</h1>
    </div>
  </v-container>
</template>



<script>

export default {
  name: "page",

  layout({ store }) {
    console.log(store.state.frame.frame)
    return store.state.frame.frame.layout || "panel_on_bottom";
  },



  data() {
    return {
      nodata: false,
      nopage: false,

      page: {
        id: null,
        title: null,
        icon: null,
        type: null,
      },
      simplepage: null,
      pdfpage: null,
      iframepage: null,
      gallerypage: null,
      videopage: null,
    };
  },

  async fetch() {
    try {
      this.page = await this.$axios.$get("/api/page/" + this.id);
    } catch {
      this.nopage = true;
    }

    if (this.page.type == "good") {
      this.$router.replace('/shop/' + this.id)
      return 
    }

    try {
      var data = await this.$axios.$get(
        "/api/" + this.page.type + "/" + this.id
      );
      if (data) this[this.page.type] = data;
    } catch {
      this.nodata = true;
    }
  },

  async asyncData({ params }) {
    const id = params.page;
    return { id };
  },
};
</script>
