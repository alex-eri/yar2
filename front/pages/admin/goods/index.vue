<template>

  <v-card flat>
    <v-card-actions>  

        <v-btn class="ma-2 success" icon
         :to="'/admin/goods/new'"> <v-icon  >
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
          :color="item.enabled? 'success' : ''"
          @click="enable(item)"
        > <v-icon >
        mdi-eye
      </v-icon></v-btn>
        <v-btn
          icon

         :to="'/admin/goods/'+item.id"> <v-icon >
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

 name:'admin-pages',

  data() {
      return {
        search: null,
        headers: [{text:'id', value:'id'}, {text:'Наименование', value:'title'}, {text:"Код", value:'code'}, {text:"Штрихкод", value:'barcode'}, {text:"Действия", value:"actions"} ],
        allpages:[],
      };
  },

  methods: {
    async enable(item) {
      var result = await this.$axios.$post('/api/goodenable/'+item.id, {enabled: !item.enabled})
      item.enabled = result.enabled
      var i = this.allpages.findIndex(e=>e.id==item.id)
      this.$set(this.allpages, i , item)
    },

    async remove(item) {
      if (confirm('Удалить "'+ item.title  +'"?'))
              await this.$axios.$delete('/api/page/'+item.id)
            await this.$fetch()
          }
  },

  async fetch() {
        this.allpages = await this.$axios.$get('/api/goods')
      }
  }

</script>
