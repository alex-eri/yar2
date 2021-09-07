<template>
<v-row class="align-center justify-center fill-height" >
    <v-col md=6 lg=4 sm=10 >
  <v-card :elevation="$vuetify.breakpoint.xsOnly ? 0 : 4">
    <form @submit.prevent="activate">
      <v-card-title>Активация</v-card-title>
     <v-card-text>
        <v-text-field label="Код установки" type="text" readonly v-model="lic.serial" />
 
        <v-text-field label="Ключ киоска" type="text" v-model="lic.hwkey" />
   </v-card-text>
   <v-card-actions>
        <v-btn type="submit" block class="primary">Активировать</v-btn>
   </v-card-actions>
    </form>
  </v-card>
    </v-col>
</v-row>
</template>

<script>
export default {
  data() {
    return {
      lic: {
        serial: '',
        hwkey: ''
      }
    }
  },
  async fetch() {

    let response = await this.$axios.get('/api/hardware/' + this.$route.query.hid)
    console.log(response)
    this.lic = response['data']
  },
  methods: {
    async activate() {
      try {
        let response = await this.$axios.post('/api/hardware/' + this.$route.query.hid, this.lic )
        this.$router.push({ name: 'admin-pages'})
      } catch (err) {
        console.log(err)
      }
    }
  },
  head() {
      return {
        title: "Активация",
      }
    }
}
</script>