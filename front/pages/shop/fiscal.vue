<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="8">
        <v-alert :type="alerttype">{{ action }} </v-alert></v-col
      >
    </v-row>
  </v-container>
</template>

<script>
function sleep(time) {
  return new Promise((resolve) => setTimeout(resolve, time * 1000));
}
import { mapMutations } from "vuex";
import { mapActions } from "vuex";

export default {
  data() {
    return {
      alerttype: 'info',
      action: "Формируется чек...",
    };
  },
  computed: {
    order() {
      return this.$store.state.shop.order;
    },
  },
  async fetch() {
    try {
      if ( this.$store.state.peripheral.hasorderprinter ) {
        this.action = "Печать заказа...";
        var taskprint = await this.$axios.$post("/api/receipt/order", this.order);
      }

    this.action = "Формируется чек..."
    var task = await this.$axios.$post("/api/receipt/sell", this.order);
    var fiscal;
    this.action = "Печать чека...";
    do {
      var taskcheck = await this.$axios.$get("/api/receipt/status/" + task.uuid);
      await sleep(3);
      console.log(taskcheck)
      fiscal = taskcheck.results[0];
      console.log(fiscal)
    } while (!(fiscal && fiscal.status == "ready"));

      this.fiscal(fiscal);
      } catch (error){
        console.log(error)

        this.alerttype = 'error'
        this.action = error.response.statusText
      }
      this.$router.replace("/");
  },
  methods: {
    ...mapActions({
      fiscal: "shop/fiscal",
    }),
  },
};
</script>