<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="12" sm="10" lg="6" xl="4" md="8">
        <v-card>
          <v-card-title>Возврат по заказу №{{ order.id }}</v-card-title>
        </v-card>
      </v-col></v-row
    ></v-container
  >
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
      currency: "₽",
      cashout_error: "",
      hascashout: false,
      cash: {
        type: "cash",
        ammount: 0,
        bills: [],
      },
    };
  },

  async fetch() {
    await this.cancel();
  },

  methods: {
    async cancel() {
      var self = this;

      await this.returngoods();

      this.cash.ammount = this.order.payments
        .filter((p) => p.type == "cash")
        .reduce((a, b) => a + (b.ammount || 0), 0);

      var hascashout;
      try {
        hascashout = await this.$axios.$post("/atm/lcdm/status", {});
      } catch {
        this.hascashout = false;
      }

      if (hascashout)
        if (hascashout.error == 49 || hascashout.error == 48) {
          this.hascashout = true;
        } else {
          this.cashout_error = `${
            hascashout.description
          }: ${hascashout.error.toString(16)}`;
        }

      if (this.hascashout) {
        try {
          if (this.cash.ammount > this.total) {
            var cashout = await this.$axios.$post("/atm/lcdm/dispense", {
              ammount: -(this.total - this.cash.ammount),
            });
            for (const debit of cashout.debit) {
              this.cash.ammount += debit.ammount;
              this.cash.bills.push(debit);
            }
            this.cash.ammount += cashout.out;
          }
        } catch (error) {
          this.cash.status = error.response.status;
          this.cash.status_text = error.response.statusText;
          this.cash.message = error.response.data;
        }
        await this.setpayment(this.cash);
      }

      for (const el of this.order.payments.filter(
        (p) => p.type == "electronicaly"
      )) {
        var payment;
        try {
          if (el.link) {
            payment = await this.$axios.$post("/atm/sber/run", {
              command: `8 ${el.ammount} 0 QSELECT ${el.link}`, //cancel
            });
          } else {
            payment = await this.$axios.$post("/atm/sber/run", {
              command: `8 ${el.ammount}`, //cancel
            });
          }
          payment.ammount = el.ammount;
          payment.type = "electronicaly.refund";
          //el.canceled = true;
        } catch (error) {
          console.log(error.response);
          payment.status = error.response.status;
          payment.status_text = error.response.statusText;
          payment.message = error.response.data;
        }
        await this.setpayment(payment);
      }

      this.cartReset();
      this.$router.replace("/");
    },

    ...mapActions({
      returngoods: "shop/returngoods",
      setpayment: "shop/payment",
      fiscal: "shop/fiscal",
    }),

    ...mapMutations({
      cartReset: "shop/reset",
    }),
  },

  computed: {
    paid() {
      return this.$store.state.shop.order.credit;
    },
    hasbank() {
      return this.$store.state.peripheral.hasbank;
    },
    hascash() {
      return this.$store.state.peripheral.hascash;
    },

    order() {
      return this.$store.state.shop.order;
    },
    total() {
      return this.$store.state.shop.order.debit;
    },
  },
};
</script>

