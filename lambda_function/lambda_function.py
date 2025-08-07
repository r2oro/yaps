# Python Lambda function which handles API PUT and POST request to update pet information
# and GET request to retrieve pet information 
# Pet information contains only pet type and price
# Table name is retrived from environment variable
import json
import boto3
import os
import logging
from decimal import Decimal

logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource('dynamodb')
table_name = os.environ['TABLE_NAME']
table = dynamodb.Table(table_name)

def lambda_handler(event, context):
    logger.info(f"Received event: {json.dumps(event)}")
    if event['httpMethod'] == 'POST':
        return create_pets(event)
    elif event['httpMethod'] == 'PUT':
        return update_pet(event)
    elif event['httpMethod'] == 'GET':
        return get_pet(event)
    elif event['httpMethod'] == 'DELETE':
        return delete_pet(event)
    else:
        return {
            'statusCode': 400,
            'body': json.dumps('Unsupported method')
        }

# Create a new or update list of pets
# If the pet already exists, it will be updated with the new price
# If the pet does not exist, it will be created
def create_pets(event):
    try:
        pets = json.loads(event['body']) if isinstance(event['body'], str) else event['body']

        for pet in pets:
            pet_type = pet['type']
            price = pet['price']
            
            if not pet_type or not price:
                return {
                    'statusCode': 400,
                    'body': json.dumps('Invalid input')
                }
            
            item = {
                'type': pet_type,
                'price': Decimal(str(price))  
            }
            logger.info(f"Creating/updating pet: {item}")
            table.put_item(Item=item)
            
        return {
            'statusCode': 201,
            'body': json.dumps('Pets updated successfully')
        }
    except Exception as e:
        logger.error(f"Error creating pet: {str(e)}")
        logger.error("Traceback:", exc_info=True)
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error creating pet: {str(e)}')
        }
    
def update_pet(event):
    try:
        pet_type = event['pathParameters']['type']
        query_params = event.get('queryStringParameters')
        
        if query_params and 'price' in query_params:
            price = query_params['price']
        else:
            raise ValueError("Query parameter 'cost' is required") 
        
        if not pet_type or not price:
            return {
                'statusCode': 400,
                'body': json.dumps('Invalid input')
            }
        
        item = {
            'type': pet_type,
            'price': Decimal(str(price))
        }
        
        table.put_item(Item=item)
        
        return {
            'statusCode': 200,
            'body': json.dumps('Pet updated successfully')
        }
    except Exception as e:
        logger.error(f"Error updating pet: {str(e)}")
        logger.error("Traceback:", exc_info=True)
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error updating pet: {str(e)}')
        }   

def get_pet(event):
    try:
        pathParameters = event.get('pathParameters')
        if not pathParameters:
            response = table.scan()
            for item in response.get('Items', []):
                item['price'] = float(item['price'])
            return {
                'statusCode': 200,
                'body': json.dumps(response.get('Items', []))
            }

        pet_type = event['pathParameters']['type']
        response = table.get_item(Key={'type': pet_type})
        
        if 'Item' not in response:
            return {
                'statusCode': 404,
                'body': json.dumps('Pet not found')
            }
        response['Item']['price'] = float(response['Item']['price'])
        return {
            'statusCode': 200,
            'body': json.dumps(response['Item'])
        }
    except Exception as e:
        logger.error(f"Error retrieving pet: {str(e)}")
        logger.error("Traceback:", exc_info=True)
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error retrieving pet: {str(e)}')
        }

def delete_pet(event):
    try:
        pet_type = event['pathParameters']['type']
        if not pet_type:
            return {
                'statusCode': 400,
                'body': json.dumps('Invalid input')
            }

        if get_pet(event)['statusCode'] != 200:
            return {
                'statusCode': 404,
                'body': json.dumps(f'Pet entity with type {pet_type} could not be deleted')
            }
       
        response = table.delete_item(Key={'type': pet_type})
        
        if response.get('ResponseMetadata', {}).get('HTTPStatusCode') != 200:
            return {
                'statusCode': 404,
                'body': json.dumps('Pet not found')
            }
        
        return {
            'statusCode': 200,
            'body': json.dumps('Pet deleted successfully')
        }
    except Exception as e:
        logger.error(f"Error deleting pet: {str(e)}")
        logger.error("Traceback:", exc_info=True)
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error deleting pet: {str(e)}')
        }
