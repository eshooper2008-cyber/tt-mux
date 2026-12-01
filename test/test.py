import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_mux(dut):
    dut.ena.value = 1
    dut.clk.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 1


    for sel in range(4):
        for data in range(16):
            dut.ui_in.value = (sel<<4)|data
            await Timer(1,unit="ns")
            expected = (data>>sel) & 1
            assert dut.uo_out.value == expected, f"Failed for sel={sel}, data={data}"
