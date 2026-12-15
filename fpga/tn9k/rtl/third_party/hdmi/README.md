# HDMI packet and TMDS encoder

These files come from the ACG525-V2 reference project at revision `322feda769c3d4b104525f5410ca46fd4196892f`. That project imported the encoder from [thisiseth/tang-primer-25k-spi-io at `cce99075`](https://github.com/thisiseth/tang-primer-25k-spi-io/tree/cce99075f06d0946c8a70c221118df2c4b57fe2a/src/fpga/spi_io_bridge/src/hdmi), based on [Sameer Puri's hdl-util/hdmi](https://github.com/hdl-util/hdmi). See [LICENSE-MIT](LICENSE-MIT).

The encoder generates parallel TMDS symbols and HDMI audio packets. The Tang Nano 9K wrapper provides the Gowin PLL and serializers. For the 720p pixel clock, the packet bit selection and TMDS encoder are pipelined. The HDMI control, guard-band, and RGB paths carry matching delays.
