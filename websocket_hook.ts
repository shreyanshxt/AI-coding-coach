import { useState, useEffect, useCallback, useRef } from 'react'

interface WebSocketMessage {
  type: string
  data: any
  client_id?: string
  timestamp?: number
}

interface UseWebSocketReturn {
  connectionStatus: 'connecting' | 'connected' | 'disconnected' | 'error'
  sendMessage: (message: WebSocketMessage) => void
  lastMessage: WebSocketMessage | null
  reconnect: () => void
}

export function useWebSocket(url?: string): UseWebSocketReturn {
  const [connectionStatus, setConnectionStatus] = useState<'connecting' | 'connected' | 'disconnected' | 'error'>('disconnected')
  const [lastMessage, setLastMessage] = useState<WebSocketMessage | null>(null)
  const wsRef = useRef<WebSocket | null>(null)
  const reconnectTimeoutRef = useRef<NodeJS.Timeout | null>(null)
  const clientIdRef = useRef<string>(generateClientId())

  const wsUrl = url || `ws://localhost:8000/ws/${clientIdRef.current}`

  const connect = useCallback(() => {
    try {
      setConnectionStatus('connecting')
      
      // Close existing connection if any
      if (wsRef.current && wsRef.current.readyState === WebSocket.OPEN) {
        wsRef.current.close()
      }

      wsRef.current = new WebSocket(wsUrl)

      wsRef.current.onopen = () => {
        setConnectionStatus('connected')
        console.log('WebSocket connected')
        
        // Send session start message
        if (wsRef.current) {
          wsRef.current.send(JSON.stringify({
            type: 'session_start',
            client_id: clientIdRef.current,
            timestamp: Date.now()
          }))
        }
      }

      wsRef.current.onmessage = (event) => {
        try {
          const message = JSON.parse(event.data)
          setLastMessage(message)
          console.log('WebSocket message received:', message)
        } catch (error) {
          console.error('Failed to parse WebSocket message:', error)
        }
      }

      wsRef.current.onclose = (event) => {
        console.log('WebSocket closed:', event.code, event.reason)
        setConnectionStatus('disconnected')
        
        // Attempt to reconnect after 3 seconds if not manually closed
        if (!event.wasClean) {
          reconnectTimeoutRef.current = setTimeout(() => {
            connect()
          }, 3000)
        }
      }

      wsRef.current.onerror = (error) => {
        console.error('WebSocket error:', error)
        setConnectionStatus('error')
      }

    } catch (error) {
      console.error('Failed to connect WebSocket:', error)
      setConnectionStatus('error')
    }
  }, [wsUrl])

  const sendMessage = useCallback((message: WebSocketMessage) => {
    if (wsRef.current && wsRef.current.readyState === WebSocket.OPEN) {
      const messageWithMetadata = {
        ...message,
        client_id: clientIdRef.current,
        timestamp: Date.now()
      }
      
      try {
        wsRef.current.send(JSON.stringify(messageWithMetadata))
        console.log('WebSocket message sent:', messageWithMetadata)
      } catch (error) {
        console.error('Failed to send WebSocket message:', error)
      }
    } else {
      console.warn('WebSocket is not connected. Message not sent:', message)
    }
  }, [])

  const reconnect = useCallback(() => {
    if (reconnectTimeoutRef.current) {
      clearTimeout(reconnectTimeoutRef.current)
      reconnectTimeoutRef.current = null
    }
    connect()
  }, [connect])

  useEffect(() => {
    connect()

    return () => {
      if (reconnectTimeoutRef.current) {
        clearTimeout(reconnectTimeoutRef.current)
      }
      if (wsRef.current) {
        wsRef.current.close()
      }
    }
  }, [connect])

  return {
    connectionStatus,
    sendMessage,
    lastMessage,
    reconnect
  }
}

function generateClientId(): string {
  return `client_${Math.random().toString(36).substr(2, 9)}_${Date.now()}`
}