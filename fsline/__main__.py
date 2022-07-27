

if __name__ == "__main__":
    import pyximport; pyximport.install(build_in_temp=True, reload_support=True, language_level=3)
    from . import kiosk
    kiosk.main()
