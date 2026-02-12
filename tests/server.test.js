const request = require('supertest');
const app = require('../src/server');

describe('API Endpoints', () => {
  afterAll((done) => {
    done();
  });

  test('GET / should return service info', async () => {
    const response = await request(app).get('/');
    expect(response.statusCode).toBe(200);
    expect(response.body).toHaveProperty('service');
    expect(response.body).toHaveProperty('version');
  });

  test('GET /health should return healthy status', async () => {
    const response = await request(app).get('/health');
    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe('healthy');
  });

  test('GET /ready should return ready status', async () => {
    const response = await request(app).get('/ready');
    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe('ready');
  });

  test('GET /api/data should return data array', async () => {
    const response = await request(app).get('/api/data');
    expect(response.statusCode).toBe(200);
    expect(Array.isArray(response.body.data)).toBe(true);
  });

  test('GET /metrics should return prometheus metrics', async () => {
    const response = await request(app).get('/metrics');
    expect(response.statusCode).toBe(200);
    expect(response.text).toContain('http_request_duration_seconds');
  });
});
