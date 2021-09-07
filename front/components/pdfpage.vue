<template>


<v-container class="d-flex flex-wrap " id="pdfcontainer"  fill-height>


<loading v-if="loading" style=""/>
    <v-card v-for="i in numPages"
			:key="i"  tile elevation="4" class="mr-4 mb-4" :width="zoom" >
    <client-only placeholder="Загрузка...">
        <!-- <pdf
            :id="i"
            :src="src"
            :page="i"
            :annotation="true"
            :resize="true"
            @loading="handle_loading"
            @link-clicked="handle_pdf_link"
		>
           <template slot="loading">
      <loading />
    </template>
        </pdf>
        
                    @loaded="handle_loading"
            @link-clicked="handle_pdf_link"
            @page-loaded="progress"
        
         -->
        <pdf
            :id="'page'+i"
            :src="src"
            :page="i"
            @link-clicked="pagelink($event)"

		>
           <template slot="loading">
      <loading />
    </template>
        </pdf>


    </client-only>
    </v-card>

</v-container>

</template>

<style src="pdfvuer/dist/pdfvuer.css"></style>

<script>

//import pdfvuer from 'pdfvuer'
//import 'pdfjs-dist/build/pdf.worker.entry'
import pdf from 'vue-pdf'



  export default {
    components: {
	//	'pdf': pdfvuer
    'pdf': pdf
	},
    props: ['page','content'],
    data () {
      return {
          zoom: 'calc(100% - 0px)', // 'calc(50% - 16px)'
          src: undefined,
          numPages: undefined,
          loading: true,
          pdf: undefined,
          observer: undefined,
      }
    },
    async fetch() {
        var self = this;
        //this.src = pdfvuer.createLoadingTask(this.content.url)
        this.src = pdf.createLoadingTask(this.content.url)
        this.pdf = await this.src.promise
        this.numPages = this.pdf.numPages;
        this.loading = false
        this.observe()
    },




    methods:{


    observe: function() {
        console.log('obs')
        const config = { childList: true, subtree: true };
        var links = [];
        const callback = function(mutationsList, observer) {
            
            for(const mutation of mutationsList) {

                if (mutation.type === 'childList') {

                    if (mutation.target.classList.contains('annotationLayer')) {
                        links = mutation.target.querySelectorAll('A')
                        links.forEach(
                            function(link) {
                              if (link.classList.contains('internalLink')) {
                                
                              } else {
                                link.href='#'
                              }
                              }
                        )
                    }
                }
            }
        };

        const observer = new MutationObserver(callback);
        observer.observe(document.getElementById('pdfcontainer'), config);
        this.observer = observer

      },


      pagelink: function (num) {
        var page = document.getElementById('page'+String(num));
        page.scrollIntoView();
        },

      // handle_loading: function (loading) {
      //     console.log(this)
      //     //if (loading) return
      //     var hyperlinks = document.getElementById('pdfcontainer').querySelectorAll('a');
      //     for (var i=0; i<hyperlinks.length; i++){
      //       if (hyperlinks[i].className != 'internalLink'){
      //           hyperlinks[i].onclick = function(e) {
      //           e.preventDefault();
      //           }
      //       }
      //       };

      // },



      // handle_pdf_link: function (params) {
      //   console.log(params);

      //   //var page = document.getElementById(String(params.pageNumber));
      //   //page.scrollIntoView();
      //   },

    }

  }
</script>