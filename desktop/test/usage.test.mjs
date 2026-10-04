// What the shell reads off the system for the page's CPU and memory meter.

import assert from 'node:assert/strict'
import { describe, it } from 'node:test'

import {
  UsageMeter,
  coreTimes,
  parseProcStat,
  parseProcStatm,
  parsePsLine,
  readProcess,
} from '../usage.mjs'

describe('process usage', () => {
  it('reads processor seconds from /proc stat, whatever the program is called', () => {
    // utime 1234 and stime 66 ticks: 13 seconds.
    const stat =
      '4242 (live-mix (host) x) S 1 4242 4242 0 -1 4194304 900 0 0 0 1234 66 0 0 20 0 9 0 5000 1 2'
    assert.equal(parseProcStat(stat), 13)
    assert.equal(parseProcStat('garbage'), null)
  })

  it('reads resident memory from /proc statm', () => {
    assert.equal(parseProcStatm('52000 2500 1200 30 0 9000 0'), 2500 * 4096)
  })

  it('reads the time and memory columns of ps, on macOS and elsewhere', () => {
    assert.deepEqual(parsePsLine('  0:01.23  45678'), { cpuSec: 1.23, memoryBytes: 45678 * 1024 })
    assert.deepEqual(parsePsLine('12:34.50 100'), { cpuSec: 754.5, memoryBytes: 102400 })
    assert.deepEqual(parsePsLine('01:02:03 8'), { cpuSec: 3723, memoryBytes: 8192 })
    assert.deepEqual(parsePsLine('2-00:00:01 8'), { cpuSec: 172801, memoryBytes: 8192 })
    assert.equal(parsePsLine(''), null)
  })

  it('reads this process, where the system has a way', async () => {
    const usage = await readProcess(process.pid)
    if (process.platform !== 'linux' && process.platform !== 'darwin') {
      assert.equal(usage, null)
      return
    }
    assert.ok(usage)
    assert.ok(usage.cpuSec > 0)
    assert.ok(usage.memoryBytes > 10 * 1024 * 1024)
    assert.equal(await readProcess(2 ** 30), null)
  })

  it('sums the cores', () => {
    const times = { user: 30, nice: 0, sys: 10, irq: 0, idle: 60 }
    assert.deepEqual(coreTimes([{ times }, { times }]), { busy: 80, total: 200 })
  })
})

describe('UsageMeter', () => {
  const appMetrics = [
    { cpu: { percentCPUUsage: 12 }, memory: { workingSetSize: 200_000 } },
    { cpu: { percentCPUUsage: 3 }, memory: { workingSetSize: 50_000 } },
  ]

  it('sums the app\'s processes and reads the computer', async () => {
    const meter = new UsageMeter()
    const first = await meter.read(appMetrics, undefined, 1000)
    assert.ok(Math.abs(first.app.cpu - 0.15) < 1e-9)
    assert.equal(first.app.memoryBytes, 250_000 * 1024)
    assert.equal(first.host, null)
    assert.ok(first.system.cores >= 1)
    assert.ok(first.system.memoryBytes > first.system.freeMemoryBytes)
    // A share needs two readings.
    assert.equal(first.system.cpu, null)
    // Something for the cores to have done in between.
    for (let i = 0, sink = 0; i < 3e7; i += 1) sink += Math.sqrt(i)
    const second = await meter.read(appMetrics, undefined, 2000)
    if (second.system.cpu !== null) assert.ok(second.system.cpu >= 0 && second.system.cpu <= 1)
  })

  it('reads another process\'s share of a core between two readings', async (t) => {
    if (process.platform !== 'linux' && process.platform !== 'darwin') return t.skip('no ps or /proc')
    const meter = new UsageMeter()
    const started = Date.now()
    const first = await meter.read([], process.pid, started)
    assert.ok(first.host)
    assert.equal(first.host.cpu, null)
    // Keep this process busy for a while: it is the one being read. On a
    // machine with more to do than cores it gets less than a whole one, so the
    // reading is held against what the process itself says it was given.
    const before = process.cpuUsage()
    while (Date.now() - started < 400) Math.sqrt(Math.random())
    const ended = Date.now()
    const second = await meter.read([], process.pid, ended)
    const used = process.cpuUsage(before)
    const given = (used.user + used.system) / 1000 / (ended - started)
    assert.ok(second.host)
    assert.ok(given > 0.05, `this process was given ${given} of a core`)
    const share = second.host.cpu
    assert.ok(Math.abs(share - given) < 0.35 && share < 1.6, `share of a core: ${share}, given ${given}`)
    assert.ok(second.host.memoryBytes > 10 * 1024 * 1024)
    // A process that is gone reads as no host.
    assert.equal((await meter.read([], 2 ** 30, Date.now())).host, null)
  })
})
