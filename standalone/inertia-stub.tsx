// Stands in for @inertiajs/react in the standalone build, where there is no
// server to visit. Only the surface the live page touches is covered.
import { useEffect, useState, type ReactNode } from 'react'

const SERVER_ONLY = 'This needs the Rails app. Use the Local tab to load your own files.'

export function Head({ title }: { title?: string; children?: ReactNode }) {
  useEffect(() => {
    if (title) document.title = title
  }, [title])
  return null
}

interface VisitOptions {
  onError?: (errors: Record<string, string>) => void
}

export const router = {
  post(_url: string, _data?: unknown, options?: VisitOptions) {
    options?.onError?.({ server: SERVER_ONLY })
  },
  delete(_url: string, options?: VisitOptions) {
    options?.onError?.({ server: SERVER_ONLY })
  },
  // Nothing to fetch again: there is no server behind the page.
  reload() {},
}

export function useForm<T extends Record<string, unknown>>(initial: T) {
  const [data, setAll] = useState<T>(initial)
  const [errors, setErrors] = useState<Partial<Record<keyof T, string>>>({})

  return {
    data,
    errors,
    processing: false,
    setData<K extends keyof T>(key: K, value: T[K]) {
      setAll((previous) => ({ ...previous, [key]: value }))
    },
    post(_url: string, _options?: unknown) {
      // Every field carries the message, since the caller may render only one of them.
      setErrors(Object.fromEntries(Object.keys(initial).map((key) => [key, SERVER_ONLY])) as Partial<Record<keyof T, string>>)
    },
    reset() {
      setAll(initial)
      setErrors({})
    },
  }
}
