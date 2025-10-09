# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_root = Rails.root.join('swagger').to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under openapi_root
  # By default, the operations defined in spec files are added to the first
  # document below. You can override this behavior by adding a openapi_spec tag to the
  # the root example_group in your specs, e.g. describe '...', openapi_spec: 'v2/swagger.json'
  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Sleep Tracker API',
        version: 'v1',
        description: 'API for tracking sleep sessions with clock in/out functionality',
        contact: {
          name: 'Sleep Tracker API',
          email: 'ediprakoso@gmail.com'
        }
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Development server'
        },
        {
          url: 'https://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'api.sleeptracker.com'
            }
          },
          description: 'Production server'
        }
      ],
      components: {
        securitySchemes: {
          UserID: {
            type: 'apiKey',
            in: 'header',
            name: 'X-User-ID',
            description: 'User UUID for authentication'
          }
        },
        schemas: {
          ClockInSuccessResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              },
              data: {
                type: 'object',
                properties: {
                  id: {
                    type: 'string',
                    format: 'uuid',
                    example: '74ffcd5e-13ef-4d9e-8e09-64b1f8e2d01f'
                  },
                  sleep_at: {
                    type: 'string',
                    format: 'date-time',
                    example: '2025-10-06T22:15:00Z'
                  }
                }
              }
            }
          },
          ClockOutSuccessResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              },
              data: {
                type: 'object',
                properties: {
                  id: {
                    type: 'string',
                    format: 'uuid',
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa99'
                  },
                  user_id: {
                    type: 'string',
                    format: 'uuid',
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa12'
                  },
                  sleep_at: {
                    type: 'string',
                    format: 'date-time',
                    example: '2025-10-06T22:00:00Z'
                  },
                  wake_at: {
                    type: 'string',
                    format: 'date-time',
                    example: '2025-10-07T06:00:00Z'
                  },
                  duration_seconds: {
                    type: 'integer',
                    example: 28800
                  }
                }
              }
            }
          },
          FollowSuccessResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              },
              data: {
                type: 'object',
                properties: {
                  follower_id: {
                    type: 'string',
                    format: 'uuid',
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa99'
                  },
                  followed_id: {
                    type: 'string',
                    format: 'uuid',
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa12'
                  },
                  followed_user_name: {
                    type: 'string',
                    example: 'John Doe'
                  }
                }
              }
            }
          },
          UnfollowSuccessResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              }
            }
          },
          FriendsSleepRecordsResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              },
              data: {
                type: 'array',
                items: {
                  type: 'object',
                  properties: {
                    user: {
                      type: 'object',
                      properties: {
                        id: {
                          type: 'string',
                          format: 'uuid',
                          example: '0192d6a6-b2c6-7ca1-8653-8d246e6eab45'
                        },
                        name: {
                          type: 'string',
                          example: 'Bob'
                        }
                      }
                    },
                    sleep_at: {
                      type: 'string',
                      format: 'date-time',
                      example: '2025-09-29T22:30:00Z'
                    },
                    wake_at: {
                      type: 'string',
                      format: 'date-time',
                      example: '2025-09-30T06:45:00Z'
                    },
                    duration_seconds: {
                      type: 'integer',
                      example: 29700
                    }
                  }
                }
              },
              pagination: {
                type: 'object',
                properties: {
                  prev_cursor: {
                    type: 'string',
                    format: 'uuid',
                    nullable: true,
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa99'
                  },
                  next_cursor: {
                    type: 'string',
                    format: 'uuid',
                    nullable: true,
                    example: '0192d6a6-b2c6-7ca1-8653-8d246e6eaa12'
                  }
                }
              }
            }
          },
          SleepRecordsSuccessResponse: {
            type: 'object',
            properties: {
              status: {
                type: 'string',
                example: 'success'
              },
              data: {
                type: 'array',
                items: {
                  type: 'object',
                  properties: {
                    id: {
                      type: 'string',
                      format: 'uuid',
                      example: '74ffcd5e-13ef-4d9e-8e09-64b1f8e2d01f'
                    },
                    sleep_at: {
                      type: 'string',
                      format: 'date-time',
                      example: '2025-10-06T22:15:00Z'
                    },
                    wake_at: {
                      type: 'string',
                      format: 'date-time',
                      example: '2025-10-07T06:30:00Z'
                    },
                    duration_seconds: {
                      type: 'integer',
                      example: 29700
                    }
                  }
                }
              },
              pagination: {
                type: 'object',
                properties: {
                  page: {
                    type: 'integer',
                    example: 1
                  },
                  limit: {
                    type: 'integer',
                    example: 20
                  },
                  has_more: {
                    type: 'boolean',
                    example: true
                  }
                }
              }
            }
          },
          NoActivSleepErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'no active sleep found'
              }
            }
          },
          UnauthorizedErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'unauthorized'
              }
            }
          },
          SleepExistsErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'active sleep exists'
              }
            }
          },
          FollowedUserRequiredErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'followed user ID is required'
              }
            }
          },
          UserNotFoundErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'user not found'
              }
            }
          },
          AlreadyFollowErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'already following this user'
              }
            }
          },
          CantFollowYourselfErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'cannot follow/unfollow yourself'
              }
            }
          },
          NotFollowingErrorResponse: {
            type: 'object',
            properties: {
              error: {
                type: 'string',
                example: 'not following this user'
              }
            }
          }
        }
      }
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.
  # The openapi_specs configuration option has the filename including format in
  # the key, this may want to be changed to avoid putting yaml in json files.
  # Defaults to json. Accepts ':json' and ':yaml'.
  config.openapi_format = :yaml
end
