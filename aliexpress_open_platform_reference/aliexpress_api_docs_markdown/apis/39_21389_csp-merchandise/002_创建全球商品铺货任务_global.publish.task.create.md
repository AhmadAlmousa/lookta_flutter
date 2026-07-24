# 创建全球商品铺货任务

- Category: CSP-Merchandise (21389)
- Path: `global.publish.task.create`
- Method: `GET/POST`
- Doc ID: `1037`
- Latest update: 2022-09-08 10:53:18
- View count at download: 1218
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21389&path=global.publish.task.create&methodType=GET%2FPOST

## Description

创建全球铺货任务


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
| remark | String | Yes | 铺货任务备注 |
| channel_seller_id | Number | Yes | 渠道商家id, 通过global.seller.relation.query获得 |
| channel | String | Yes | AE_GLOBAL,ARISE_ES,ARISE_FR |
| global_product_id | Number | Yes | 全球商品id,通过global.product.create获得 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| task_id | String | Yes | 任务id |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "global_publish_task_create_response": {
 "task_id": "sddbs723723sdb823"
 }
}
- title: default demo example
- responseCode: {
 "code": "0",
 "task_id": "sddbs723723sdb823",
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
      "paramName": "task_id",
      "demo": "sddbs723723sdb823",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4005443,
      "apiId": "300099",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "taskId",
      "parentId": 4005437,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"任务id\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "remark",
      "demo": "new publish task",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4007194,
      "apiId": "300099",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "remark",
      "parentId": 4005428,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"铺货任务备注\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel_seller_id",
      "demo": "23282832",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4005429,
      "apiId": "300099",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4005428,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道商家id, 通过global.seller.relation.query获得\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel",
      "demo": "ARISE_ES",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4005432,
      "apiId": "300099",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channel",
      "parentId": 4005428,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"AE_GLOBAL,ARISE_ES,ARISE_FR\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "global_product_id",
      "demo": "4000231312312323",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4005433,
      "apiId": "300099",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "globalProductId",
      "parentId": 4005428,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"全球商品id,通过global.product.create获得\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"global.publish.task.create\");\nrequest.addApiParameter(\"remark\", \"new publish task\");\nrequest.addApiParameter(\"channel_seller_id\", \"23282832\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"global_product_id\", \"4000231312312323\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('global.publish.task.create');\n$request->addApiParam('remark','new publish task');\n$request->addApiParam('channel_seller_id','23282832');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('global_product_id','4000231312312323');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"global.publish.task.create\");\nrequest.AddApiParameter(\"remark\", \"new publish task\");\nrequest.AddApiParameter(\"channel_seller_id\", \"23282832\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"global_product_id\", \"4000231312312323\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('global.publish.task.create')\nrequest.add_api_parameter(\"remark\", \"new publish task\")\nrequest.add_api_parameter(\"channel_seller_id\", \"23282832\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"global_product_id\", \"4000231312312323\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('global.publish.task.create')\nrequest.add_api_param('remark', 'new publish task')\nrequest.add_api_param('channel_seller_id', '23282832')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('global_product_id', '4000231312312323')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'global.publish.task.create' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814715286' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'remark=new+publish+task' \\\n-d 'channel_seller_id=23282832' \\\n-d 'channel=ARISE_ES' \\\n-d 'global_product_id=4000231312312323' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1195,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"global_publish_task_create_response\": {\n    \"task_id\": \"sddbs723723sdb823\"\n  }\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"task_id\": \"sddbs723723sdb823\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1037,
    "lastModified": "2022-09-08 10:53:18",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1218,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1037,
        "errorCodes": {
          "data": [],
          "id": null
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
          "id": 1196
        },
        "title": "创建全球商品铺货任务",
        "path": "global.publish.task.create",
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
                  "paramName": "task_id",
                  "demo": "sddbs723723sdb823",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4005443,
                  "apiId": "300099",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "taskId",
                  "parentId": 4005437,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"任务id\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "remark",
                  "demo": "new publish task",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4007194,
                  "apiId": "300099",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "remark",
                  "parentId": 4005428,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"铺货任务备注\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel_seller_id",
                  "demo": "23282832",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4005429,
                  "apiId": "300099",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4005428,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道商家id, 通过global.seller.relation.query获得\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel",
                  "demo": "ARISE_ES",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4005432,
                  "apiId": "300099",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channel",
                  "parentId": 4005428,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"AE_GLOBAL,ARISE_ES,ARISE_FR\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "global_product_id",
                  "demo": "4000231312312323",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4005433,
                  "apiId": "300099",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "globalProductId",
                  "parentId": 4005428,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"全球商品id,通过global.product.create获得\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"global.publish.task.create\");\nrequest.addApiParameter(\"remark\", \"new publish task\");\nrequest.addApiParameter(\"channel_seller_id\", \"23282832\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"global_product_id\", \"4000231312312323\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('global.publish.task.create');\n$request->addApiParam('remark','new publish task');\n$request->addApiParam('channel_seller_id','23282832');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('global_product_id','4000231312312323');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"global.publish.task.create\");\nrequest.AddApiParameter(\"remark\", \"new publish task\");\nrequest.AddApiParameter(\"channel_seller_id\", \"23282832\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"global_product_id\", \"4000231312312323\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('global.publish.task.create')\nrequest.add_api_parameter(\"remark\", \"new publish task\")\nrequest.add_api_parameter(\"channel_seller_id\", \"23282832\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"global_product_id\", \"4000231312312323\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('global.publish.task.create')\nrequest.add_api_param('remark', 'new publish task')\nrequest.add_api_param('channel_seller_id', '23282832')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('global_product_id', '4000231312312323')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'global.publish.task.create' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814715286' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'remark=new+publish+task' \\\n-d 'channel_seller_id=23282832' \\\n-d 'channel=ARISE_ES' \\\n-d 'global_product_id=4000231312312323' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1195,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"global_publish_task_create_response\": {\n    \"task_id\": \"sddbs723723sdb823\"\n  }\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"task_id\": \"sddbs723723sdb823\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1195
        },
        "endpointParams": {
          "data": [],
          "id": 1196
        },
        "lastModified": "2022-09-08 10:53:18",
        "parameters": {
          "data": [
            {
              "treeId": 4007194,
              "data": [],
              "children": [],
              "name": "remark",
              "id": 1196,
              "type": "String",
              "required": true,
              "desc": "铺货任务备注"
            },
            {
              "treeId": 4005429,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 1196,
              "type": "Number",
              "required": true,
              "desc": "渠道商家id, 通过global.seller.relation.query获得"
            },
            {
              "treeId": 4005432,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 1196,
              "type": "String",
              "required": true,
              "desc": "AE_GLOBAL,ARISE_ES,ARISE_FR"
            },
            {
              "treeId": 4005433,
              "data": [],
              "children": [],
              "name": "global_product_id",
              "id": 1196,
              "type": "Number",
              "required": true,
              "desc": "全球商品id,通过global.product.create获得"
            }
          ],
          "id": 1196
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1218,
        "desc": "创建全球铺货任务",
        "outputParameters": {
          "data": [
            {
              "treeId": 4005443,
              "data": [],
              "children": [],
              "name": "task_id",
              "id": 1198,
              "type": "String",
              "required": true,
              "desc": "任务id"
            }
          ],
          "id": 1198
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
