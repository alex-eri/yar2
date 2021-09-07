<template>
<v-row class="align-center justify-center fill-height" >
    <v-col md=6 lg=4 sm=10 >
  <v-card :elevation="$vuetify.breakpoint.xsOnly ? 0 : 4" dark>
    <form @submit.prevent="userLogin">
      <v-card-title>Авторизация</v-card-title>
     <v-card-text>
        <v-text-field label="Пользователь" type="text" v-model="login.username" autocomplete="username"/>
 
        <v-text-field label="Пароль" type="password" v-model="login.password" autocomplete="current-password"/>
   </v-card-text>
   <v-card-actions>
        <v-btn type="submit" block class="primary">Войти</v-btn>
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
      login: {
        username: '',
        password: ''
      }
    }
  },
  methods: {
    async userLogin() {
      try {
        let response = await this.$auth.login({ data: this.login })
        console.log(response)
      } catch (err) {
        console.log(err)
      }
      console.log(this.$auth)
    }
  },
  head() {
      return {
        title: "Вход",
      }
    }
  
}
</script>