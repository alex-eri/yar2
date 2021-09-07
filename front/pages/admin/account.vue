<template>

  <v-form ref="accountform" @submit.prevent="submit"
  v-model="valid"
    >
 <v-card flat>
    <v-card-actions>
        <h1> Пользователь </h1>
<v-spacer />
 <v-btn type=submit color="primary" class="float-right">Сохранить</v-btn>


  </v-card-actions>
        <v-text-field readonly label="Пользователь" type="text" v-model="login.username" autocomplete="username"/>
 
        <v-text-field required label="Пароль" type="password" v-model="login.password" autocomplete="current-password"/>

        <v-text-field required label="Новое имя" type="text" v-model="login.newusername" autocomplete="newusername"/>

<v-text-field required label="Новый пароль" type="password" v-model="login.newpassword1" autocomplete="new-password"/>
<v-text-field required label="Новый пароль ещё раз" type="password" v-model="login.newpassword2" autocomplete="new-password"/>
 </v-card>
  </v-form>

</template>



<script>
  export default {
  layout: 'admin',
  name: 'admin',
  data() {
      return {
          valid: false,
          login: {
                username: 'admin',
                newusername: 'admin',
                password: '',
             newpassword1:'',
             newpassword2:'',
          }
      };
  },

    async fetch() {

        this.login.username = this.$auth.user.username
        this.login.newusername = this.$auth.user.username

    },

  methods: {

      async submit() {
            this.$refs.accountform.validate()
          
          if (this.login.newpassword1 != this.login.newpassword2) {
                alert('Пароли не совпадают')
          }

          if (this.valid) {
              try {
                let resp = await this.$axios.post('/api/auth/change', this.login);
              } catch {
                alert('Ошибка')
              }
          }
        

      },

      async re () {

          this.$auth.refreshTokens()
      }

  }


  }

</script>
