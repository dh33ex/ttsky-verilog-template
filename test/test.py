# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


async def ui_in_tick(dut):
    await Timer(70, unit='ns')
    dut.ui_in.value = 1
    await Timer(140, unit='ns')
    dut.ui_in.value = 0
    await Timer(70, unit='ns')


async def i2c_send_index(dut, addr, index, op):
    # send start signal
    dut.uio_in.value = 0
    await Timer(140, unit='ns')
    dut.ui_in.value = 0
    await Timer(140, unit='ns')

    for bit in '{0:07b}'.format(addr):
        dut.uio_in.value = int(bit[0], 10)
        await ui_in_tick(dut)

    dut.uio_in.value = op  # R/W
    await ui_in_tick(dut)

    assert dut.uio_oe.value[0] == 1
    await ui_in_tick(dut) # wait ack

    for bit in '{0:08b}'.format(index):
        dut.uio_in.value = int(bit[0], 10)
        await ui_in_tick(dut)

    assert dut.uio_oe.value[0] == 1
    await ui_in_tick(dut) # wait ack


async def i2c_write(dut, addr, index, data):
    await i2c_send_index(dut, addr, index, 0)

    for bit in '{0:08b}'.format(data):
        dut.uio_in.value = int(bit[0], 10)
        await ui_in_tick(dut)

    assert dut.uio_oe.value[0] == 1
    await ui_in_tick(dut) # wait ack

    # send stop signal
    dut.ui_in.value = 1
    await Timer(140, unit='ns')
    dut.uio_in.value = 1
    await Timer(140, unit='ns')


async def i2c_read(dut, addr, index):
    await i2c_send_index(dut, addr, index, 0)
    # send stop signal
    dut.ui_in.value = 1
    await Timer(140, unit='ns')
    dut.uio_in.value = 1
    await Timer(140, unit='ns')

    # send start signal
    dut.uio_in.value = 0
    await Timer(140, unit='ns')
    dut.ui_in.value = 0
    await Timer(140, unit='ns')
    
    for bit in '{0:07b}'.format(addr):
        dut.uio_in.value = int(bit[0], 10)
        await ui_in_tick(dut)

    dut.uio_in.value = 1  # read
    await ui_in_tick(dut)

    assert dut.uio_oe.value[0] == 1
    await ui_in_tick(dut) # wait ack

    res = 0
    for bit in range(8):
        res = (res << 1) + int(0 if dut.uio_oe.value[0] == '1' else 1)
        await ui_in_tick(dut)

    dut.uio_in.value[0] == 0
    await ui_in_tick(dut) # send ack

    # send stop signal
    dut.ui_in.value = 1
    await Timer(140, unit='ns')
    dut.uio_in.value = 1
    await Timer(140, unit='ns')

    return res


async def des_write_block(dut, data, size, base):
    for i in range(size):
        await i2c_write(dut, 0x50, base+i, (data >> (i*8))&0xFF)

async def des_read_block(dut, size, base):
    res = 0
    for i in range(size):
        res = (res << 8) + await i2c_read(dut, 0x50, base+size-1-i)
    return res

@cocotb.test()
async def test_project_1(dut):
    dut._log.info("Start")

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.uio_in.value = 1
    dut.ui_in.value = 1
    dut.rst_n.value = 0
    await Timer(140, unit='ns')
    dut.rst_n.value = 1
    await Timer(140, unit='ns')

    dut._log.info("Test ready flag behaviour")

    await i2c_write(dut, 0x50, 0x18, 0x0)
    await i2c_write(dut, 0x50, 0x18, 0x2)
    await Timer(1, unit='ms')
    res = await i2c_read(dut, 0x50, 0x18)
    await Timer(1, unit='ms')

    assert res == 0x6


@cocotb.test()
async def test_project_2(dut):
    dut._log.info("Start")

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.uio_in.value = 1
    dut.ui_in.value = 1
    dut.rst_n.value = 0
    await Timer(140, unit='ns')
    dut.rst_n.value = 1
    await Timer(140, unit='ns')

    dut._log.info("Test decryption and encryption")

    # write key
    await des_write_block(dut, 0x0123456789ABCDEF, 8, 16)

    # disable module
    await i2c_write(dut, 0x50, 0x18, 0x0)
    # write data 
    await des_write_block(dut, 0x4E6F772069732074, 8, 8)
    # enable module and choose encryption
    await i2c_write(dut, 0x50, 0x18, 0x2)
    # read encryption result
    res = await des_read_block(dut, 8, 0)
    dut._log.info(hex(res))

    assert res == 0x3FA40E8A984D4815

    # disable module
    await i2c_write(dut, 0x50, 0x18, 0x0)
    # write data 
    await des_write_block(dut, 0x3FA40E8A984D4815, 8, 8)
    # enable module and choose decryption
    await i2c_write(dut, 0x50, 0x18, 0x3)
    # read decryption result
    res = await des_read_block(dut, 8, 0)
    dut._log.info(hex(res))

    assert res == 0x4E6F772069732074
    await Timer(1, unit='ms')
