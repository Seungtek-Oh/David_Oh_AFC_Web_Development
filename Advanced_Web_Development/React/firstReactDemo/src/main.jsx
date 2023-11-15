import React from "react"
// required for render to index.html
import ReactDOM from 'react-dom/client'
// styling
import App from './App.jsx'
// styling
import './index.css'

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
