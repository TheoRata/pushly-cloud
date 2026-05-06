import { buildHealthResponse } from '../../utils/health'

export default defineEventHandler(() => buildHealthResponse())
