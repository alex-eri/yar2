export const state = () => ({
    frame:{
        id: 1,
        layout: 'panel_on_bottom',
        theme: 'light',
        colors: {},
        page_home:1
        }
  })


  export const mutations = {
    reset(state, frame) {
      state.frame=frame
    }
  }

