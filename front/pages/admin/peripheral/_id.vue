<template>
    <div>{{peripheral}}</div>
</template>

<script>
export default {
  layout: "admin",
  data() { return {
    peripheral:{
      type: null,
      driver: null
  }} },
  async asyncData({ params }) {
    const id = params.id;
    return { id };
  },
  async fetch() {
    if (this.id !== "new") {
      this.peripheral = await this.$axios.$get("/api/peripheral/"+this.id)
    }
  }
}
</script>