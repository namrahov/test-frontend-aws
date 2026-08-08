import { useState } from 'react'

const MAX_LENGTH = 1000

export default function App() {
  const [text, setText] = useState('')
  const [status, setStatus] = useState(null)
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event) {
    event.preventDefault()

    const trimmed = text.trim()
    if (!trimmed) {
      setStatus({ type: 'error', message: 'Please enter some text.' })
      return
    }

    setSubmitting(true)
    setStatus(null)

    try {
      const response = await fetch('/api/messages', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ text: trimmed }),
      })

      const body = await response.json().catch(() => null)

      if (!response.ok) {
        throw new Error(body?.message ?? `Request failed with status ${response.status}`)
      }

      setStatus({ type: 'success', message: `Saved to PostgreSQL with id ${body.id}.` })
      setText('')
    } catch (error) {
      setStatus({ type: 'error', message: error.message })
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <main className="page">
      <form className="card" onSubmit={handleSubmit}>
        <h1>Save a message</h1>
        <p className="hint">The text is sent to test-backend and stored in PostgreSQL.</p>

        <label htmlFor="text">Text</label>
        <input
          id="text"
          name="text"
          type="text"
          value={text}
          maxLength={MAX_LENGTH}
          placeholder="Type something…"
          autoComplete="off"
          onChange={(event) => setText(event.target.value)}
        />
        <span className="counter">
          {text.length} / {MAX_LENGTH}
        </span>

        <button type="submit" disabled={submitting}>
          {submitting ? 'Saving…' : 'Save'}
        </button>

        {status && (
          <p className={`status status--${status.type}`} role="status">
            {status.message}
          </p>
        )}
      </form>
    </main>
  )
}
