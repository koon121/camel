import { useEffect, useState } from 'react'
import axios from 'axios'

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000'

function App() {
  const [projects, setProjects] = useState<string[]>([])
  const [selectedProject, setSelectedProject] = useState('demo')
  const [log, setLog] = useState('Ready to manage projects')

  useEffect(() => {
    axios.get<string[]>(`${API_URL}/projects/list`).then(res => setProjects(res.data)).catch(() => setLog('Failed to fetch projects'))
  }, [])

  const run = async (endpoint: string) => {
    try {
      const res = await axios.post(`${API_URL}/projects/${endpoint}`, { name: selectedProject })
      setLog(res.data.output)
    } catch (err: any) {
      setLog(err.response?.data?.detail || 'Error')
    }
  }

  return (
    <div className="app">
      <h1>React + FastAPI Template</h1>
      <div className="controls">
        <input value={selectedProject} onChange={e => setSelectedProject(e.target.value)} />
        <button onClick={() => run('create')}>Create</button>
        <button onClick={() => run('build')}>Build</button>
        <button onClick={() => run('run')}>Run</button>
      </div>
      <pre>{log}</pre>
      <h2>Existing projects</h2>
      <ul>
        {projects.map((p) => <li key={p}>{p}</li>)}
      </ul>
    </div>
  )
}

export default App
