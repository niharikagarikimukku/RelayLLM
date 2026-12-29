import axios from 'axios';
export interface GatewayStatus { application: string; phase: string }
export async function fetchStatus(): Promise<GatewayStatus> {
  const response = await axios.get<GatewayStatus>('/api/status', { timeout: 5000 });
  return response.data;
}

