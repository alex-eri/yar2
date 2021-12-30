export const state = () => ({
    devices:[],
    hascash: false,
    hasbank: false,
    hasqr: false,
    haschange: false,
    hasorderprinter: true
})

export const mutations = {

    set(store, devices) {
        store.devices = devices
        store.hasbank = devices.findIndex( e => e.type == "acquiring") >= 0
    }

}