<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="8">
        <v-alert v-if="payment.status_text" type="error">{{
          payment.status_text
        }}</v-alert>
        <v-alert v-else type="info">
          Следуйте инструкциям на терминале
         
        </v-alert>
        </v-col
      >
    </v-row>
  </v-container>
</template>

<script>
import { mapMutations } from "vuex";
import { mapActions } from "vuex";

function sleep(time) {
  return new Promise((resolve) => setTimeout(resolve, time * 1000));
}

export default {
  data() {
    return {
      payment: {
        ammount: 0,
        status_text:''
      },
    };
  },
  computed: {
    order() {
      return this.$store.state.shop.order;
    },
    total() {
      return this.order.goods.reduce(function (a, b) {
        return a + Math.floor(b.price * b.count * 100) / 100;
      }, 0);
    },
    paid() {
      return this.order.payments.reduce(function (a, b) {
        return a + (b.ammount || 0);
      }, 0);
    },
  },
  async fetch() {
    console.log("aq51");
    var ammount = this.total - this.paid;
    const self = this;
    try {
      this.payment = await this.$axios.$post("/api/acquiring", {
        ammount: ammount,
      });
    } catch (error) {
      console.log(error.response);
      this.payment.status = error.response.status;
      this.payment.status_text = error.response.statusText;
      this.payment.message = error.response.data;
      console.log(this.$router);
    }
    await this.setpayment(this.payment);
    console.log("aq99")
    console.log(this.total - this.paid)
    if (this.total - this.paid < 0.01) {
      this.$router.replace("/shop/fiscal");
    } else {
      console.log('sleep')
      await sleep(5);
      console.log('sleepd')
      this.$router.replace("/shop/checkout");
    }
  },
  methods: {
    ...mapActions({
      setpayment: "shop/payment",
    }),
  },
};
</script>