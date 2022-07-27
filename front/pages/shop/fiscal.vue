<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="8">
        <v-alert :type="alerttype">{{ action }} </v-alert>
        <!-- <v-btn @click="confirm('Ошибка устаненна?') && fetch()" v-if="alerttype=='error'" block>Повторить</v-btn> -->

        <v-card v-if="print.order">
          <v-card-title>Распечатать заказ?</v-card-title>
          <v-card-actions>
            <v-btn @click="print.order(true)">Да</v-btn>
            <v-btn @click="print.order(false)">Не нужно</v-btn>
          </v-card-actions>
        </v-card>

        <v-card v-if="print.fiscal">
          <v-card-title>Распечатать чек?</v-card-title>
          <v-card-actions>
            <v-text-field
              label="e-mail"
              v-model="clientemail"
              type="email"
              :rules="[rules.email]"
            ></v-text-field>
          </v-card-actions>
          <v-card-actions>
            <v-btn @click="print.fiscal(true)">Бумажный</v-btn>
            <v-btn @click="print.fiscal('mail')" :disabled="!clientemailok"
              >Отправить на почту</v-btn
            >
            <v-btn @click="print.fiscal(false)">Не нужно</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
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
      alerttype: "info",
      action: "Формируется чек...",
      clientemail: "",
      clientemailok: false,
      print: {
        order: null,
        fiscal: null,
      },
      rules: {
        email: (value) => {
          const pattern =
            /^(([^<>()[\]\\.,;:\s@"]+(\.[^<>()[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
          this.clientemailok = pattern.test(value);
          return this.clientemailok || "Не правильный e-mail.";
        },
      },
    };
  },
  computed: {
    devices() {
      return this.$store.state.peripheral;
    },
    order() {
      return this.$store.state.shop.order;
    },
  },
  async fetch() {
    let self = this;
    if (!this.order.id) {
      this.reset();
      this.$router.replace("/");
      return;
    }
    try {
      this.printorder();
    } catch (error) {
      this.alerttype = "error";
      this.action = error.response.statusText;
      await sleep(30);
    }

    if (this.$store.state.peripheral.hasfiscal) {
      try {
        this.action = "Формируется чек...";
        var task = await this.$axios.$post("/api/receipt/sell", this.order);
        var fiscal;
        this.action = "Печать чека...";
        if (task.uuid) {
          do {
            await sleep(1);
            var taskcheck = await this.$axios.$get(
              "/api/receipt/status/" + task.uuid
            );
            await sleep(3);
            fiscal = taskcheck.results[0];
            console.log(fiscal);
          } while (!fiscal || fiscal.status == "inProgress");
          if (fiscal.error.code == 0) {
            this.alerttype = "success";
            this.action = fiscal.error.description;
          } else {
            this.alerttype = "error";
            this.action = fiscal.error.description;
            await sleep(30);
          }
        } else {
          fiscal = task;
        }

        this.action = "Возьмите чек";

        await sleep(5);
      } catch (error) {
        this.alerttype = "error";
        this.action = error.response.statusText;
        await sleep(30);
      }
      try {
      await this.fiscal(fiscal);
      } catch (error) {
          console.log(error)
      }
    }

    this.cartReset();
    this.$router.replace("/");
  },
  methods: {
    async printorder() {
      var needprint;
      if (this.devices.printer) {
        this.action = "Печать заказа...";
        if (this.devices.printer.options.print == "ask") {
          var needprintp = new Promise((resolve, reject) => {
            self.order = resolve;
          });
          needprint = await needprintp;
        } else {
          needprint = this.devices.printer.options.print;
        }
        var taskprint = await this.$axios.$post(
          "/api/receipt/order",
          this.order
        );
      }
    },

    ...mapMutations({
      cartReset: "shop/reset",
    }),
    ...mapActions({
      fiscal: "shop/fiscal",
    }),
  },
};
</script>