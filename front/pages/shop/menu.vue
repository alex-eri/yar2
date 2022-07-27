<template>
  <v-row>
    <v-col>
      <v-card >
        <v-card-actions>
          <v-text-field v-model="password" type="password" clearable label="Пароль"></v-text-field>
        </v-card-actions>
      </v-card>
  <br/>
      <v-card v-if="password == userpassword">
        <v-card-actions >
          <v-btn @click="shiftaction('openShift')"
            ><v-icon left> mdi-cash-register </v-icon>открыть смену</v-btn
          >
          <v-btn @click="shiftaction('closeShift')"
            ><v-icon left> mdi-close </v-icon>закрыть смену</v-btn
          >
        </v-card-actions>
        <v-card-actions>
          <v-btn @click="bankaction('sync')"
            ><v-icon left> mdi-bank </v-icon>сверка итогов сбербанк</v-btn
          >
        </v-card-actions>
        <v-card-actions>
          <v-switch model="toprint" label="Печатать"></v-switch>
        </v-card-actions>

        <v-card-text>
          <v-alert :type="alerttype">{{ alert }} </v-alert></v-card-text
        >
      </v-card>
    </v-col>
  </v-row>
</template>

<script>
export default {
  layout({ store }) {
    return store.state.frame.frame.layout || "panel_on_bottom";
  },
  data() {
    return {
      userpassword: "9501784487",
      password: "",
      search: null,
      toprint: false,
      alert: "",
      alerttype: null,
    };
  },

  methods: {
    async bankaction(action) {
      var task = await this.$axios.$post("/atm/sber/" + action, {
        electronically: !this.toprint,
      });
    },

    async shiftaction(action) {
      this.alerttype = "info";
      this.alert = "Формируется отчёт...";
      var task = await this.$axios.$post("/api/shift/" + action, {
        electronically: !this.toprint,
      });

      if (task.uuid) {
        var fiscal;
        this.alert = "Выполнение отчёта...";

        do {
          await sleep(3);
          var taskcheck = await this.$axios.$get(
            "/api/receipt/status/" + task.uuid
          );
          fiscal = taskcheck.results[0];
          console.log(fiscal);
        } while (!fiscal || fiscal.status == "inProgress");

        if (fiscal.error.code == 0) this.alerttype = "success";
        else this.alerttype = "warning";
        this.alert = fiscal.error.description;
      } else {
        this.alerttype = "success";
        this.alert = "ok";
      }
    },
  },
};
</script>

<style>
</style>