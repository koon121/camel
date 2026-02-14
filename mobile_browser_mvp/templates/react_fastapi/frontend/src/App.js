import React, { useState, useEffect } from 'react';
import axios from 'axios';
import './App.css';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:8001';

function App() {
  const [message, setMessage] = useState('');
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    try {
      const response = await axios.get(`${API_URL}/`);
      setMessage(response.data.message);
      setLoading(false);
    } catch (error) {
      console.error('Error fetching data:', error);
      setMessage('Error connecting to backend');
      setLoading(false);
    }
  };

  const fetchItems = async () => {
    try {
      const response = await axios.get(`${API_URL}/items`);
      setItems(response.data);
    } catch (error) {
      console.error('Error fetching items:', error);
    }
  };

  const addItem = async () => {
    try {
      const newItem = { name: `Item ${items.length + 1}`, description: 'Sample item' };
      const response = await axios.post(`${API_URL}/items`, newItem);
      setItems([...items, response.data]);
    } catch (error) {
      console.error('Error adding item:', error);
    }
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>React + FastAPI Template</h1>
        {loading ? (
          <p>Loading...</p>
        ) : (
          <p>{message}</p>
        )}
        <div className="actions">
          <button onClick={fetchItems}>Fetch Items</button>
          <button onClick={addItem}>Add Item</button>
        </div>
        <div className="items">
          {items.map((item, index) => (
            <div key={index} className="item">
              <h3>{item.name}</h3>
              <p>{item.description}</p>
            </div>
          ))}
        </div>
      </header>
    </div>
  );
}

export default App;
