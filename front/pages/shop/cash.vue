<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="8">
        <v-alert v-if="payment.status_text" type="error">{{
          payment.status_text
        }}</v-alert>
        <v-alert v-else type="info" prominent>
          Внесите купюры в купюроприёмник. Осталось внести
          {{ total - payment.ammount }}
        </v-alert>
        <v-alert type="warning" dense outlined v-if="hascashout==false">
          Автомат здачи не выдаёт. {{cashout_error}}
        </v-alert>
        <v-btn @click="cancel()" :disabled="realcancel" block
          >Отмена</v-btn
        >
      </v-col>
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
      timeout: 7,
      realcancel: false,
      hascashout: false,
      cashout_error: '',
      payment: {
        ammount: 0,
        status_text: "",
        bills: [],
        type: "cash",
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
    var ammount = this.total - this.paid;
    const self = this;

    var hascashout;
    try {
      hascashout = await this.$axios.$post("/atm/lcdm/status", {});
    } catch {
      this.hascashout = false;
    }

    if (hascashout) 
      if ((hascashout.error == 49 || hascashout.error == 48)) {
        this.hascashout = true;
      } else {
        this.cashout_error = `${hascashout.description}: ${hascashout.error.toString(16)}`;
      }

    try {
      await this.$axios.$post("/atm/cashcode/enable", {});
      while (this.payment.ammount < this.total) {
        if (this.realcancel) break;
        try {
          var bill = await this.$axios.$post("/atm/cashcode/get_bill", {});
        } catch {
          continue;
        }
        if (!bill.credit) continue;
        console.log(bill);
        for (const credit of bill.credit) {
          this.payment.ammount += credit.denomination;
          this.payment.bills.push(credit);
        }
      }
      await this.$axios.$post("/atm/cashcode/disable", {});
    } catch (error) {
      console.log(error.response);
      this.payment.status = error.response.status;
      this.payment.status_text = error.response.statusText;
      this.payment.message = error.response.data;
    }

    try {
      if (this.payment.ammount > this.total) {
        var cashout = await this.$axios.$post("/atm/lcdm/dispense", {
          ammount: -(this.total - this.payment.ammount),
        });
        for (const debit of cashout.debit) {
          this.payment.ammount += debit.ammount;
          this.payment.bills.push(debit);
        }
        this.payment.ammount += cashout.out;
      }
    } catch (error) {
      this.payment.status = error.response.status;
      this.payment.status_text = error.response.statusText;
      this.payment.message = error.response.data;
    }

    await this.setpayment(this.payment);
    if (this.total - this.paid < 0.01) {
      await sleep(0.5);
      this.$router.replace("/shop/fiscal");
    } else {
      await sleep(5);
      this.$router.replace("/shop/checkout");
    }
  },
  methods: {
    async cancel () {
      this.realcancel = true;
      await this.$axios.$post("/atm/cashcode/disable", {});
    },
    ...mapActions({
      setpayment: "shop/payment",
    }),
  },
};
</script>