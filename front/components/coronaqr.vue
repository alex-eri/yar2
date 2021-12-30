<template>
<v-container class="ma-0 pa-6 simplepagecontainer" fluid >
<v-row>
<v-col>
    <h1 v-if="page.title[0]!=' '" >{{page.title}}</h1>
    <form @submit.prevent="urlsubmit" id=urlform>
    <input id='urlinput' name='url' :value="url" _vkenabled="false"  />
    </form>
    
</v-col>
</v-row>
<v-row>
  <v-col>
    <p class="text-center">Поднесите <span v-if='items.length'>следующий</span> QR код к сканеру</p>
  </v-col>
</v-row>
<v-row
      class="d-flex flex-wrap justify-space-around align-center mt-6 mb-6"
      flat
      tile
>
    <v-col  v-for="p in items"
        :key="p.unrzFull"
        class="pa-2"
        flat
        md=6
        lg=4
        >
        <v-card elevation="2">
            <v-card-title style="word-break: normal;">{{p.title}} №&nbsp;{{p.unrzFull}}</v-card-title>
            <v-card-title> 
                <v-btn block rounded :color="p.textstatus.cls" >{{p.textstatus.certStatusName}}</v-btn></v-card-title>
            <hr/>
            <v-card-text v-for="a in p.attrs" :key="a.type"> {{a.title}}: {{a.value}}</v-card-text>
        </v-card>
    </v-col>
</v-row>
<v-row>
  <v-col>
    <p v-if='items.length' class="text-center" >Проверьте данные действующего сертификата</p>
  </v-col>
</v-row>

<v-snackbar
  v-model="error"
  :timeout="15000"
  centered
  absolute
  color='error'
  ><h2 class='title'>Ошибка: {{error}}</h2>
</v-snackbar>

</v-container>
</template>

<style>

#urlform {
    position: absolute;
    left: -99999px;
}

.simplepagecontainer {
 min-height: 100%; 
}
</style>



<script>
// https://www.gosuslugi.ru/covid-cert/verify/9370000025271002?lang=ru&ck=d89507489eb513a968f12c4d4c5025e6
// https://www.gosuslugi.ru/api/covid-cert/v3/cert/check/9370000025271002?lang=ru&ck=d89507489eb513a968f12c4d4c5025e6


// {"items":[{"type":"VACCINE_CERT","unrz":"370000025271002","unrzFull":"9370000025271002",
// "attrs":[{"type":"fio","title":"ФИО","entitle":"Full name","envalue":"B**** S***** V***********","value":"Б**** С***** В***********","order":1},{"type":"birthDate","title":"Дата рождения","entitle":"Date of birth","envalue":"01.01.1968","value":"01.01.1968","order":2},{"type":"passport","title":"Паспорт","entitle":"National passport","envalue":"24** ***524","value":"24** ***524","order":3}],
//"title":"Сертификат вакцинации от COVID-19","entitle":"COVID-19 vaccination certificate",
//"qr":"iVBORw0KGgoAAAANSUhEUgAAAPoAAAD6AQAAAACgl2eQAAADfElEQVR4Xu2YUW4lIQwE4SJw/1vsUcxFIFVmIq2iVZSPHX8FKdE8qCf1uttmsu18v/60rztf1i9w10+AaK2vs/bcY8yzYszo/G7TgyJgHU7H6CfmOjH6Wrvvefb0oApAEz8csRnIVCFrelAIIM7Nvjt6PW1tVAP5fM7uAYVdG7YU0JO1GzahUZ4MDZ/+cvNlQF3rX8uDIsBl2yDLH7apUxscPs1bAmSjSLWmYNPTN6FlFQE2Sk99G5sMCr/D+WEb1QDMDXzpK4u1jSwip5lVeRFAnyKItCJqOzgsWM82uiILALJBfUZX6c5BMi1dxqgIsEuzUexWOhevEI1v1Onp7vcBRnj2iQrTItijhwS3CKBQ7KsNxqpxr2y/QXTvhHkfyGFlq9yoEhQvFkRuv1cD+HkYVTPiNr3Tl3WikYoAdi9iUNgLLxbvl+1AqwFsEmUtCyPLPnUzL+1xswIwJ6i0ZFTM8KJa76qAY1EQp09D2EcDZJ2KAD9ty8I8xSeDkjLtqNu87wOkY5gSr9OwYejj/RiYIgsAFIkwujg+GZTuW2fmtwhAE34xuU0qt5ucmBf+dbMAOJkN2kbE3NpFbvJQBChqoWplbsyPJ/l4RRYA1MNm2TnMecxRko8Wqwa45qQyOHJjlfBt5UkNkGZN+oXopG0UDO4ovAqgURihqqQ0N7oWLjCM7i0C7kLWcn5RtO0X/OLIIVYBZIUIrWpt5O4nfvsCXAXwssfUGg7z6QylZjMHmXgNkFPMRoVEoYUaqZMWqgJ8x8Qk7hOW2uxlh7l6i4CV+XBaPJYxxVt2scprAIg0xulFtxx9s2e40+at5PuA5lCX5u42M+EfA/B+owgwLTk+UJpBVZ3VGu35V7wPRM4r7DrplXPDcWb1RppVAORLndK0ahmTYcdI7yog8jrLGrFBcEOvvFuMbg1wx0U6Zk6mObFGYW6LAP8GRh9hzf+d0bfQLdT3m6j3gZuN7rggrvp2NyKvthpALVmgltm1YkezjNEqAo5jjOJMu7g5Rjw3MDzUAZYmWyX6Sa1doVSuCkg1qIQxr6HecKDj4mPW6wDDwtGxc3ham3Cm0zk2chVgPdKw5sUiOY/5aZ8ve2VA+EqBWT46Ugb0PIUAsna+ZqTW5vi6w70KoEheJzk9xdE3Ta8FKwLC0Ib+mBnmBp6Zn2i2Tw3w/foF7voPwAc8Sw7Qgj0tcgAAAABJRU5ErkJggg==",
//"status":"1","order":0,"expiredAt":"23.07.2022","serviceUnavailable":false}],"hasNext":false}

  export default {
    props: ['page'],
    data () {
      return {
          url: '',
          items: [],
          error: '',
      }
    },

    mounted() {
        document.body.addEventListener('keydown', (e)=>{ document.getElementById('urlinput').focus()}, true)
    },

    beforeUnmount() {
        window.getEventListeners(document.body).keydown.array.forEach(element => {
            document.body.removeEventListener(element.type, element.listener, element.useCapture)
        });
        
    },

    methods: {
        async urlsubmit(ev) {
            this.items = []
            let items = []
            console.log(ev.target['url'].value)
            let num=''; let ck='';
            this.error = '';
            try {
                let url = new URL(ev.target['url'].value)
                ev.target['url'].value = ''
                if (url.host.search('gosuslugi\.ru')>=0) {
                    ck = url.searchParams.get('ck')
                    num = url.pathname.split('/').at(-1)
                } else {
                    this.error = "Неверный адрес в QR коде"
                    return
                }
            } catch (err){
                console.error(err)
                this.error = "Неверный тип QR кода"
                return
            }
            try {
                let data = await this.$axios.$get("https://www.gosuslugi.ru/api/covid-cert/v3/cert/check/"+num+"?lang=ru&ck="+ck)
                 console.log(data)
                items = data.items
                console.log(this.items)
            } catch (err){
                this.error = "Сертификат не найден"
                console.error(err)
            }
            items.forEach((el)=>{ el.textstatus = this.certstatus(el)})
            items.sort((a,b)=>{ 
              if (a.textstatus.cls === 'success' && b.textstatus.cls === 'error') return -1
              if (b.textstatus.cls === 'success' && a.textstatus.cls === 'error') return 1
              return 0
              })
            this.items = items;
        },
        certstatus(cert) {
      var cls = 'success';
      var self = {};
      switch (cert.type) {
        case 'TEMPORARY_CERT':
          if (cert.status === 'OK') {
            cls = 'success';
            self.certStatusName = 'Действителен';
            self.encertStatusName = 'Valid';
          } else if (cert.status === 'CANCELED') {
            cls = 'error';
            self.certStatusName = 'Аннулирован';
            self.encertStatusName = 'Cancelled';
          } else if (cert.status === 'EXPIRED') {
            cls = 'error';
            self.certStatusName = 'Срок истёк ' + cert.expiredAt;
            self.encertStatusName = 'Expired ' + cert.expiredAt;
          } else if (cert.status === "404") {
            cls = 'error';
            self.certStatusName = 'Не найден';
            self.encertStatusName = 'Not found';
          } else {
            cls = 'error';
            self.certStatusName = 'Не действителен';
            self.encertStatusName = 'error';
          }
          break;
        case 'VACCINE_CERT':
          if (cert.status === '1') {
            cls = 'success';
            self.certStatusName = 'Действителен';
            self.encertStatusName = 'Valid';
          } else if (cert.status === "404") {
            cls = 'error';
            self.certStatusName = 'Не найден';
            self.encertStatusName = 'Not found';
          } else {
            cls = 'error';
            self.certStatusName = 'Не действителен';
            self.encertStatusName = 'error';
          }
          break;
        case 'COVID_TEST':
          if (cert.status === "404") {
            cls = 'error';
            self.certStatusName = 'Не найден';
            self.encertStatusName = 'Not found';
          } else if (cert.status !== '0' && cert.status !== '3' && cert.expired !== '1') {
            if (cert.status && cert.status.toLocaleLowerCase() !== 'отрицательный') {
              cls = 'error';
              self.encertStatusName = 'Positive';
            } else {
              cls = 'success';
              self.encertStatusName = 'Negative';
            }
            self.certStatusName = cert.status;
          } else if (cert.status === '3' || cert.expired === '1') {
            cls = 'error';
            self.certStatusName = 'Срок истёк ' + cert.expiredAt;
            self.encertStatusName = 'Expired ' + cert.expiredAt;
          } else {
            cls = 'error';
            self.certStatusName = 'Не действителен';
            self.encertStatusName = 'error';
          }
          break;
        case 'ILLNESS_FACT':
          if (cert.status === '1') {
            cls = 'success';
            self.certStatusName = 'Переболел';
            self.encertStatusName = 'Recovered';
          } else if (cert.status === '3' && cert.expiredAt) {
            cls = 'error';
            self.certStatusName = 'Срок истёк ' + cert.expiredAt;
            self.encertStatusName = 'Expired ' + cert.expiredAt;
          } else if (cert.status === "404") {
            cls = 'error';
            self.certStatusName = 'Не найдено';
            self.encertStatusName = 'Not found';
          } else {
            cls = 'error';
            self.certStatusName = 'Не действителен';
            self.encertStatusName = 'error';
          }
          break;
        default:
          cls = 'error';
          self.certStatusName = 'Не найден';
          self.encertStatusName = 'Not found';
      }
      self.cls = cls
      return self
        }
    }
  }
</script>