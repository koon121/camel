import React, { useState, useEffect } from 'react';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:8001';

function App() {
  const [items, setItems] = useState([]);
  const [health, setHealth] = useState(null);

  useEffect(() => {
    fetch(`${API_URL}/api/health`)
      .then(r => r.json())
      .then(setHealth)
      .catch(console.error);

    fetch(`${API_URL}/api/items`)
      .then(r => r.json())
      .then(data => setItems(data.items || []))
      .catch(console.error);
  }, []);

  return (
    <div style={{
      fontFamily: 'system-ui, sans-serif',
      maxWidth: 600,
      margin: '0 auto',
      padding: 20,
      background: '#0d1117',
      color: '#c9d1d9',
      minHeight: '100vh'
    }}>
      <h1 style={{ color: '#58a6ff' }}>My React + FastAPI App</h1>

      <div style={{
        background: '#161b22',
        padding: 16,
        borderRadius: 8,
        marginBottom: 16,
        border: '1px solid #30363d'
      }}>
        <h2 style={{ color: '#8b949e', fontSize: 14, margin: '0 0 8px' }}>
          Backend Status
        </h2>
        <p style={{ margin: 0, color: health ? '#3fb950' : '#f85149' }}>
          {health ? `✓ ${health.status}` : '✗ Connecting...'}
        </p>
      </div>

      <h2 style={{ color: '#8b949e', fontSize: 14 }}>Items from API</h2>
      <ul style={{ listStyle: 'none', padding: 0 }}>
        {items.map(item => (
          <li key={item.id} style={{
            background: '#161b22',
            padding: 12,
            borderRadius: 6,
            marginBottom: 8,
            border: '1px solid #30363d'
          }}>
            <strong style={{ color: '#58a6ff' }}>{item.name}</strong>
            <p style={{ margin: '4px 0 0', color: '#8b949e', fontSize: 13 }}>
              {item.description}
            </p>
          </li>
        ))}
      </ul>
    </div>
  );
}

export default App;
