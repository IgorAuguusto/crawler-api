class JwtService
  HMAC_SECRET = 'my$ecretK3y'

  def self.encode(payload, exp = 10.minutes.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, HMAC_SECRET, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, HMAC_SECRET, true, { algorithm: 'HS256' })
    decoded[0] 
  rescue JWT::ExpiredSignature
    raise JWT::ExpiredSignature, 'Expired token'
  rescue JWT::DecodeError
    raise JWT::DecodeError, 'Invalid token'
  end
end
