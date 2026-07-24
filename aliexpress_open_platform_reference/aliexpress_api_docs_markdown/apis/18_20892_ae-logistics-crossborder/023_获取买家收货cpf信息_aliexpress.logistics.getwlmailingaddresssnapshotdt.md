# 获取买家收货CPF信息

- Category: AE-logistics-crossborder (20892)
- Path: `aliexpress.logistics.getwlmailingaddresssnapshotdto`
- Method: `GET/POST`
- Doc ID: `665`
- Latest update: 2022-04-07 16:12:17
- View count at download: 1807
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20892&path=aliexpress.logistics.getwlmailingaddresssnapshotdto&methodType=GET%2FPOST

## Description

获取买家收货CPF信息


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | Yes | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| trade_order_id | Number | Yes | trade order id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| cpf | String | No | cpf |
| error_msg | String | No | errorMsg |
| is_success | Boolean | No | success |
| rut_no | String | No | 智利税号 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| invalid shippingAddressSnapshotId:null | This channel query is not supported | This channel query is not currently supported, only specific channels are available |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_logistics_getwlmailingaddresssnapshotdto_response": {
 "rut_no": "66778899",
 "error_msg": "ok",
 "cpf": "999988877",
 "is_success": "true"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "rut_no": "66778899",
 "error_msg": "ok",
 "code": "0",
 "cpf": "999988877",
 "is_success": "true",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "cpf",
      "demo": "999988877",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->cpf",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4020692,
      "apiId": "300385",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "cpf",
      "parentId": 4020691,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"cpf\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "error_msg",
      "demo": "ok",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->error_msg",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4020693,
      "apiId": "300385",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorMsg",
      "parentId": 4020691,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"errorMsg\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "is_success",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "result->is_success",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4020694,
      "apiId": "300385",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4020691,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"success\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "rut_no",
      "demo": "66778899",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->rut_no",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4020695,
      "apiId": "300385",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "rutNo",
      "parentId": 4020691,
      "dataSecurityLevel": "s1",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"智利税号\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "trade_order_id",
      "demo": "888899943434",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4020690,
      "apiId": "300385",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "tradeOrderId",
      "parentId": 4020689,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"trade order id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.getwlmailingaddresssnapshotdto\");\nrequest.addApiParameter(\"trade_order_id\", \"888899943434\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.getwlmailingaddresssnapshotdto');\n$request->addApiParam('trade_order_id','888899943434');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.getwlmailingaddresssnapshotdto\");\nrequest.AddApiParameter(\"trade_order_id\", \"888899943434\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.getwlmailingaddresssnapshotdto')\nrequest.add_api_parameter(\"trade_order_id\", \"888899943434\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.getwlmailingaddresssnapshotdto')\nrequest.add_api_param('trade_order_id', '888899943434')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.logistics.getwlmailingaddresssnapshotdto' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814445340' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'trade_order_id=888899943434' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 370,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_getwlmailingaddresssnapshotdto_response\": {\n    \"rut_no\": \"66778899\",\n    \"error_msg\": \"ok\",\n    \"cpf\": \"999988877\",\n    \"is_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"rut_no\": \"66778899\",\n  \"error_msg\": \"ok\",\n  \"code\": \"0\",\n  \"cpf\": \"999988877\",\n  \"is_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
}
```


## Raw API Detail JSON

```json
{
  "metadata": {},
  "data": {
    "score": "",
    "sdkDownloadsLink": "https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip",
    "suggestionList": [],
    "id": 665,
    "lastModified": "2022-04-07 16:12:17",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1807,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 665,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "This channel query is not supported",
              "code": "invalid shippingAddressSnapshotId:null",
              "data": [],
              "solution": "This channel query is not currently supported, only specific channels are available",
              "id": 372
            }
          ],
          "id": 372
        },
        "commonParameters": {
          "data": [
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "app_key",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Unique app ID issued by AE Open Platform console when you apply for an app category"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "timestamp",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "access_token",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "API interface call credentials"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign_method",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The HMAC hash algorithm you are using to calculate your signature"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Part of the authentication process that is used for identifying and verifying who is sending a request (click <a target='_blank' href='https://developers.aliexpress.com/doc.htm?docId=107468&docType=1'>here</a> for details)"
            }
          ],
          "id": 371
        },
        "title": "获取买家收货CPF信息",
        "path": "aliexpress.logistics.getwlmailingaddresssnapshotdto",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "cpf",
                  "demo": "999988877",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->cpf",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4020692,
                  "apiId": "300385",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "cpf",
                  "parentId": 4020691,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"cpf\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "error_msg",
                  "demo": "ok",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->error_msg",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4020693,
                  "apiId": "300385",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorMsg",
                  "parentId": 4020691,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"errorMsg\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "is_success",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "result->is_success",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4020694,
                  "apiId": "300385",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4020691,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"success\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "rut_no",
                  "demo": "66778899",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->rut_no",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4020695,
                  "apiId": "300385",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "rutNo",
                  "parentId": 4020691,
                  "dataSecurityLevel": "s1",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"智利税号\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "trade_order_id",
                  "demo": "888899943434",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4020690,
                  "apiId": "300385",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "tradeOrderId",
                  "parentId": 4020689,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"trade order id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.getwlmailingaddresssnapshotdto\");\nrequest.addApiParameter(\"trade_order_id\", \"888899943434\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.getwlmailingaddresssnapshotdto');\n$request->addApiParam('trade_order_id','888899943434');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.getwlmailingaddresssnapshotdto\");\nrequest.AddApiParameter(\"trade_order_id\", \"888899943434\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.getwlmailingaddresssnapshotdto')\nrequest.add_api_parameter(\"trade_order_id\", \"888899943434\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.getwlmailingaddresssnapshotdto')\nrequest.add_api_param('trade_order_id', '888899943434')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.logistics.getwlmailingaddresssnapshotdto' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814445340' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'trade_order_id=888899943434' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 370,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_getwlmailingaddresssnapshotdto_response\": {\n    \"rut_no\": \"66778899\",\n    \"error_msg\": \"ok\",\n    \"cpf\": \"999988877\",\n    \"is_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"rut_no\": \"66778899\",\n  \"error_msg\": \"ok\",\n  \"code\": \"0\",\n  \"cpf\": \"999988877\",\n  \"is_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 370
        },
        "endpointParams": {
          "data": [],
          "id": 371
        },
        "lastModified": "2022-04-07 16:12:17",
        "parameters": {
          "data": [
            {
              "treeId": 4020690,
              "data": [],
              "children": [],
              "name": "trade_order_id",
              "id": 371,
              "type": "Number",
              "required": true,
              "desc": "trade order id"
            }
          ],
          "id": 371
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1807,
        "desc": "获取买家收货CPF信息",
        "outputParameters": {
          "data": [
            {
              "treeId": 4020692,
              "data": [],
              "children": [],
              "name": "cpf",
              "id": 784,
              "type": "String",
              "required": false,
              "desc": "cpf"
            },
            {
              "treeId": 4020693,
              "data": [],
              "children": [],
              "name": "error_msg",
              "id": 784,
              "type": "String",
              "required": false,
              "desc": "errorMsg"
            },
            {
              "treeId": 4020694,
              "data": [],
              "children": [],
              "name": "is_success",
              "id": 784,
              "type": "Boolean",
              "required": false,
              "desc": "success"
            },
            {
              "treeId": 4020695,
              "data": [],
              "children": [],
              "name": "rut_no",
              "id": 784,
              "type": "String",
              "required": false,
              "desc": "智利税号"
            }
          ],
          "id": 784
        }
      }
    ]
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
