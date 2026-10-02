// What the page's CPU and memory meter asks the shell for: the app's own
// processes as Electron sees them, the plug-in host's process as the system
// sees it, and the computer. A page cannot learn any of this by itself.
//
// Every share of the processor here is of one core over the time since the
// last reading: 1 is a core kept busy, 2 is two.

import { execFile } from 'node:child_process'
import { readFile } from 'node:fs/promises'
import os from 'node:os'

/** Linux counts processor time in ticks of this many a second (`getconf CLK_TCK`). */
const LINUX_TICKS_PER_SECOND = 100
const LINUX_PAGE_BYTES = 4096

/**
 * Processor seconds a process has used, from the 14th and 15th fields of
 * /proc/<pid>/stat (user and system ticks). The second field is the
 * program's name in brackets and may itself hold spaces and brackets, so
 * the fields are counted from the last closing one.
 */
export function parseProcStat(text) {
  const fields = text.slice(text.lastIndexOf(')') + 2).split(' ')
  const ticks = Number(fields[11]) + Number(fields[12])
  return Number.isFinite(ticks) ? ticks / LINUX_TICKS_PER_SECOND : null
}

/** Bytes a process holds in memory, from the second field of /proc/<pid>/statm (resident pages). */
export function parseProcStatm(text) {
  const pages = Number(text.split(' ')[1])
  return Number.isFinite(pages) ? pages * LINUX_PAGE_BYTES : null
}

/**
 * One line of `ps -o time=,rss= -p <pid>`: processor time used, as
 * `[[dd-]hh:]mm:ss[.cc]`, and resident memory in kilobytes.
 */
export function parsePsLine(line) {
  const match = /^\s*(?:(\d+)-)?(?:(\d+):)?(\d+):(\d+(?:[.,]\d+)?)\s+(\d+)\s*$/.exec(line)
  if (!match) return null
  const [, days, hours, minutes, seconds, kilobytes] = match
  return {
    cpuSec:
      Number(days ?? 0) * 86400 +
      Number(hours ?? 0) * 3600 +
      Number(minutes) * 60 +
      Number(seconds.replace(',', '.')),
    memoryBytes: Number(kilobytes) * 1024,
  }
}

/** Processor seconds used and bytes held by one process; null when it is gone or the system will not say. */
export async function readProcess(pid, platform = process.platform) {
  try {
    if (platform === 'linux') {
      const [stat, statm] = await Promise.all([
        readFile(`/proc/${pid}/stat`, 'utf8'),
        readFile(`/proc/${pid}/statm`, 'utf8'),
      ])
      const cpuSec = parseProcStat(stat)
      const memoryBytes = parseProcStatm(statm)
      return cpuSec === null || memoryBytes === null ? null : { cpuSec, memoryBytes }
    }
    if (platform === 'darwin') {
      const line = await new Promise((resolve, reject) => {
        execFile('ps', ['-o', 'time=,rss=', '-p', String(pid)], (error, stdout) =>
          error ? reject(error) : resolve(stdout),
        )
      })
      return parsePsLine(line.trim())
    }
  } catch {
    // The process ended between two readings.
  }
  return null
}

/** Processor time every core has spent, busy and in all, in milliseconds. */
export function coreTimes(cpus = os.cpus()) {
  let busy = 0
  let total = 0
  for (const { times } of cpus) {
    const all = times.user + times.nice + times.sys + times.irq + times.idle
    total += all
    busy += all - times.idle
  }
  return { busy, total }
}

/**
 * Keeps the last reading of each figure that only says how much time was
 * used so far, and answers with what was used since.
 */
export class UsageMeter {
  #host = null
  #cores = null

  /**
   * @param {{ cpu: { percentCPUUsage: number }, memory: { workingSetSize: number } }[]} appMetrics
   *   Electron's `app.getAppMetrics()`: its own share is since the last call, in percent of a core.
   * @param {number | undefined} hostPid the plug-in host's process, when it runs
   */
  async read(appMetrics, hostPid, now = Date.now()) {
    const app = {
      cpu: appMetrics.reduce((sum, metric) => sum + metric.cpu.percentCPUUsage, 0) / 100,
      // Electron reports kilobytes.
      memoryBytes: appMetrics.reduce((sum, metric) => sum + metric.memory.workingSetSize, 0) * 1024,
    }

    let host = null
    const reading = hostPid === undefined ? null : await readProcess(hostPid)
    if (reading) {
      const before = this.#host
      const elapsedSec = before && before.pid === hostPid ? (now - before.at) / 1000 : 0
      host = {
        cpu: elapsedSec > 0 ? Math.max(0, reading.cpuSec - before.cpuSec) / elapsedSec : null,
        memoryBytes: reading.memoryBytes,
      }
      this.#host = { pid: hostPid, at: now, cpuSec: reading.cpuSec }
    } else {
      this.#host = null
    }

    const cores = coreTimes()
    const earlier = this.#cores
    this.#cores = cores
    const spent = earlier ? cores.total - earlier.total : 0
    return {
      app,
      host,
      system: {
        cores: os.cpus().length,
        memoryBytes: os.totalmem(),
        freeMemoryBytes: os.freemem(),
        cpu: spent > 0 ? (cores.busy - earlier.busy) / spent : null,
      },
    }
  }
}
