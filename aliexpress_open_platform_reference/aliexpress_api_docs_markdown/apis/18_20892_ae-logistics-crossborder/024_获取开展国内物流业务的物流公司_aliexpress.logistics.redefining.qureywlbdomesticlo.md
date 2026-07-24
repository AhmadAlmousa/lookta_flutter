# 获取开展国内物流业务的物流公司

- Category: AE-logistics-crossborder (20892)
- Path: `aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany`
- Method: `GET/POST`
- Doc ID: `648`
- Latest update: 2022-04-07 16:00:30
- View count at download: 2330
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20892&path=aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany&methodType=GET%2FPOST

## Description

创建线上发货物流订单时，若卖家选择自寄到仓库，需要填写使用的国内物流公司，此接口返回平台支持的国内物流公司信息。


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

_None documented._


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result_list | Object[] | No | result |
| &nbsp;&nbsp;&nbsp;name | String | No | name |
| &nbsp;&nbsp;&nbsp;company_id | Number | No | companyId |
| &nbsp;&nbsp;&nbsp;company_code | String | No | companyCode |
| error_desc | String | No | error description |
| result_success | Boolean | No | success |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_logistics_redefining_qureywlbdomesticlogisticscompany_response": {
 "error_desc": "System error",
 "result_list": [
 {
 "company_id": "0",
 "name": "name",
 "company_code": "companyCode"
 }
 ],
 "result_success": "true"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "error_desc": "System error",
 "result_list": [
 {
 "company_id": "0",
 "name": "name",
 "company_code": "companyCode"
 }
 ],
 "result_success": "true",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result_list",
      "demo": "",
      "required": false,
      "paramType": "9",
      "mappingValue": "result->result_list",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "name",
          "demo": "name",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 949156,
          "apiId": "150379",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "name",
          "parentId": 949155,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"name\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "company_id",
          "demo": "0",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->result_list->company_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 949157,
          "apiId": "150379",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "companyId",
          "parentId": 949155,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"companyId\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "company_code",
          "demo": "companyCode",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->company_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 949158,
          "apiId": "150379",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "companyCode",
          "parentId": 949155,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"companyCode\"}]"
        }
      ],
      "maxListSize": "",
      "id": 949155,
      "apiId": "150379",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "result",
      "parentId": 949154,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.List",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "error_desc",
      "demo": "System error",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->error_desc",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 949159,
      "apiId": "150379",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorDesc",
      "parentId": 949154,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"error description\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result_success",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "result->result_success",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 949160,
      "apiId": "150379",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 949154,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"success\"}]"
    }
  ],
  "input": [],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814446548' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
      "lang": "CURL"
    }
  ],
  "id": 280,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_qureywlbdomesticlogisticscompany_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"company_id\": \"0\",\n        \"name\": \"name\",\n        \"company_code\": \"companyCode\"\n      }\n    ],\n    \"result_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"company_id\": \"0\",\n      \"name\": \"name\",\n      \"company_code\": \"companyCode\"\n    }\n  ],\n  \"result_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 648,
    "lastModified": "2022-04-07 16:00:30",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2330,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 648,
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
          "id": 281
        },
        "title": "获取开展国内物流业务的物流公司",
        "path": "aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result_list",
                  "demo": "",
                  "required": false,
                  "paramType": "9",
                  "mappingValue": "result->result_list",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "name",
                      "demo": "name",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 949156,
                      "apiId": "150379",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "name",
                      "parentId": 949155,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"name\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "company_id",
                      "demo": "0",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->result_list->company_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 949157,
                      "apiId": "150379",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "companyId",
                      "parentId": 949155,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"companyId\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "company_code",
                      "demo": "companyCode",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->company_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 949158,
                      "apiId": "150379",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "companyCode",
                      "parentId": 949155,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"companyCode\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 949155,
                  "apiId": "150379",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "result",
                  "parentId": 949154,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.List",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "error_desc",
                  "demo": "System error",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->error_desc",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 949159,
                  "apiId": "150379",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorDesc",
                  "parentId": 949154,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"error description\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result_success",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "result->result_success",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 949160,
                  "apiId": "150379",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 949154,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"success\"}]"
                }
              ],
              "input": [],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.logistics.redefining.qureywlbdomesticlogisticscompany' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814446548' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
                  "lang": "CURL"
                }
              ],
              "id": 280,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_qureywlbdomesticlogisticscompany_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"company_id\": \"0\",\n        \"name\": \"name\",\n        \"company_code\": \"companyCode\"\n      }\n    ],\n    \"result_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"company_id\": \"0\",\n      \"name\": \"name\",\n      \"company_code\": \"companyCode\"\n    }\n  ],\n  \"result_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 280
        },
        "endpointParams": {
          "data": [],
          "id": 281
        },
        "lastModified": "2022-04-07 16:00:30",
        "parameters": {
          "data": [],
          "id": null
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2330,
        "desc": "创建线上发货物流订单时，若卖家选择自寄到仓库，需要填写使用的国内物流公司，此接口返回平台支持的国内物流公司信息。",
        "outputParameters": {
          "data": [
            {
              "treeId": 949155,
              "data": [],
              "children": [
                {
                  "treeId": 949156,
                  "data": [],
                  "children": [],
                  "name": "name",
                  "id": 755,
                  "type": "String",
                  "required": false,
                  "desc": "name"
                },
                {
                  "treeId": 949157,
                  "data": [],
                  "children": [],
                  "name": "company_id",
                  "id": 755,
                  "type": "Number",
                  "required": false,
                  "desc": "companyId"
                },
                {
                  "treeId": 949158,
                  "data": [],
                  "children": [],
                  "name": "company_code",
                  "id": 755,
                  "type": "String",
                  "required": false,
                  "desc": "companyCode"
                }
              ],
              "name": "result_list",
              "id": 755,
              "type": "Object[]",
              "required": false,
              "desc": "result"
            },
            {
              "treeId": 949159,
              "data": [],
              "children": [],
              "name": "error_desc",
              "id": 755,
              "type": "String",
              "required": false,
              "desc": "error description"
            },
            {
              "treeId": 949160,
              "data": [],
              "children": [],
              "name": "result_success",
              "id": 755,
              "type": "Boolean",
              "required": false,
              "desc": "success"
            }
          ],
          "id": 755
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
