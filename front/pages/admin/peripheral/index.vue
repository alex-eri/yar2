<template>

  <v-card flat>
    <v-card-actions>  

        <v-btn class="ma-2 success" icon
         :to="'/admin/peripheral/new'"> <v-icon  >
        mdi-plus
      </v-icon></v-btn>

      <v-text-field
        v-model="search"
        append-icon="mdi-magnify"
        label="Найти"
        clearable
        solo
        rounded
        hide-details
        dense

      ></v-text-field>
    </v-card-actions>  
    <v-data-table
      :headers="headers"
      :items="allpages"
      :search="search"
      fixed-header
 :items-per-page="-1"
hide-default-footer
    >
    
      <template v-slot:[`item.actions`]="{ item }">

        <v-btn
          icon

         :to="'/admin/peripheral/'+item.id"> <v-icon >
        mdi-pencil
      </v-icon></v-btn>

        <v-btn
          icon
         @click="remove(item)"> <v-icon >
        mdi-close
      </v-icon></v-btn>

      </template>
    
    </v-data-table>
  </v-card>

</template>

<script>
  export default {
  layout: 'admin',

 name:'admin-peripheral',

  data() {
      return {
        search: null,
        headers: [{text:'id', value:'id'}, {text:'Тип', value:'type'}, {text:"Драйвер", value:'driver'}, {text:"Действия", value:"actions"} ],
        peripheral:[],
      };
  },

  methods: {
    async remove(item) {
      if (confirm('Удалить "'+ item.title  +'"?'))
              await this.$axios.$delete('/api/peripheral/'+item.id)
            await this.$fetch()
          }
  },

  async fetch() {
        this.peripheral = await this.$axios.$get('/api/peripheral')
      }
  }

</script>
