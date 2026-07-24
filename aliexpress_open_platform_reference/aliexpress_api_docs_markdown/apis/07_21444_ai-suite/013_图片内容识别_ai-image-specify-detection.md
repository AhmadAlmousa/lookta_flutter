# 图片内容识别

- Category: AI Suite (21444)
- Path: `/ai/image/specify/detection`
- Method: `GET/POST`
- Doc ID: `1574`
- Latest update: 2024-02-28 18:30:56
- View count at download: 788
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fimage%2Fspecify%2Fdetection&methodType=GET%2FPOST

## Description

针对图片内容进行指定范围内的检测，可过滤特定内容图片。目前支持图片内是否含有工厂介绍相关检测，后续会逐步增加。如需使用请联系我们。


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | No | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| extendParams | Object | No | 扩展参数备用 |
| imageUrl | String | Yes | 图片链接 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| code | Number | Yes | 返回状态，200为成功 |
| data | Object | Yes | 返回数据结果 |
| &nbsp;&nbsp;&nbsp;imageStatus | String | Yes | 0：识别结果命中；1：识别结果不包含；2：图片无主体 |
| requestId | String | Yes | 请求唯一ID |
| success | Boolean | Yes | 是否成功 |
| resMessage | String | Yes | 返回消息 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 501 | rate limit exceed | 当前接口达到限流，请联系我们调整限流值。 |
| 700 | invalid input | 入参中存在不符合要求的输入； resMessage会返回详细的不符合要求的字段信息。 |
| 801 | model failed | 系统调用异常，可再重试调用。 |
| 900 | tpp url error | 系统调用异常，可再重试调用。 |
| 1000 | content has sensitive data, please try other input | 入参中存在未通过安全风控检测的内容，请更换输入内容再尝试。 |
| 1001 | content control failed, please retry | 风控检测调用异常，可再重试调用。 |
| 1002 | content risk filter failed, please contact us | 系统调用异常，请联系我们排查。 |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "/ai/image/specify/detection_response": {
 "code": "200",
 "data": {
 "imageStatus": "1"
 },
 "requestId": "2132f66217090057194523172e80fa",
 "success": "true",
 "resMessage": "success"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "data": {
 "imageStatus": "1"
 },
 "requestId": "2132f66217090057194523172e80fa",
 "success": "true",
 "resMessage": "success",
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
      "paramName": "code",
      "demo": "200",
      "required": true,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078516,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4078515,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回状态，200为成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "返回数据结果",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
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
          "paramName": "imageStatus",
          "demo": "1",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4078518,
          "apiId": "301745",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "imageStatus",
          "parentId": 4078517,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"0：识别结果命中；1：识别结果不包含；2：图片无主体\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4078517,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4078515,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.aidc.service.api.client.image.dto.ImageFilterResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回数据结果\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "requestId",
      "demo": "2132f66217090057194523172e80fa",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078519,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "requestId",
      "parentId": 4078515,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求唯一ID\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "success",
      "demo": "true",
      "required": true,
      "paramType": "3",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078520,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4078515,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resMessage",
      "demo": "success",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078521,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4078515,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回消息\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "extendParams",
      "demo": "{\"\":\"\"}",
      "required": false,
      "paramType": "Object",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078512,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "extendParams",
      "parentId": 4078511,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"扩展参数备用\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "imageUrl",
      "demo": "http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4078513,
      "apiId": "301745",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "imageUrl",
      "parentId": 4078511,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"图片链接\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/specify/detection\");\nrequest.addApiParameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\");\nrequest.addApiParameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/specify/detection');\n$request->addApiParam('extendParams','{\\\"\\\":\\\"\\\"}');\n$request->addApiParam('imageUrl','http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/specify/detection\");\nrequest.AddApiParameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\");\nrequest.AddApiParameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/specify/detection')\nrequest.add_api_parameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\")\nrequest.add_api_parameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/specify/detection')\nrequest.add_api_param('extendParams', '{\\\"\\\":\\\"\\\"}')\nrequest.add_api_param('imageUrl', 'http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/image/specify/detection' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814124440' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'extendParams=%7B%22%22%3A%22%22%7D' \\\n-d 'imageUrl=http%3A%2F%2Fglobal-img-cdn.1688.com%2Fimg%2Fibank%2FO1CN01BLjDeR1k9AcWXOW1R_%21%212215463714640-0-cib.jpg' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2186,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/specify/detection_response\": {\n    \"code\": \"200\",\n    \"data\": {\n      \"imageStatus\": \"1\"\n    },\n    \"requestId\": \"2132f66217090057194523172e80fa\",\n    \"success\": \"true\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"imageStatus\": \"1\"\n  },\n  \"requestId\": \"2132f66217090057194523172e80fa\",\n  \"success\": \"true\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1574,
    "lastModified": "2024-02-28 18:30:56",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 788,
    "authType": 0,
    "apiList": [
      {
        "chargeable": true,
        "method": "GET/POST",
        "docId": 1574,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "rate limit exceed",
              "code": "501",
              "data": [],
              "solution": "当前接口达到限流，请联系我们调整限流值。",
              "id": 2188
            },
            {
              "codeDesc": "invalid input",
              "code": "700",
              "data": [],
              "solution": "入参中存在不符合要求的输入； resMessage会返回详细的不符合要求的字段信息。",
              "id": 2188
            },
            {
              "codeDesc": "model failed",
              "code": "801",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2188
            },
            {
              "codeDesc": "tpp url error",
              "code": "900",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2188
            },
            {
              "codeDesc": "content has sensitive data, please try other input",
              "code": "1000",
              "data": [],
              "solution": "入参中存在未通过安全风控检测的内容，请更换输入内容再尝试。",
              "id": 2188
            },
            {
              "codeDesc": "content control failed, please retry",
              "code": "1001",
              "data": [],
              "solution": "风控检测调用异常，可再重试调用。",
              "id": 2188
            },
            {
              "codeDesc": "content risk filter failed, please contact us",
              "code": "1002",
              "data": [],
              "solution": "系统调用异常，请联系我们排查。",
              "id": 2188
            }
          ],
          "id": 2188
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
              "required": false,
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
          "id": 2187
        },
        "title": "图片内容识别",
        "path": "/ai/image/specify/detection",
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
                  "paramName": "code",
                  "demo": "200",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078516,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4078515,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回状态，200为成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "返回数据结果",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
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
                      "paramName": "imageStatus",
                      "demo": "1",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4078518,
                      "apiId": "301745",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "imageStatus",
                      "parentId": 4078517,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"0：识别结果命中；1：识别结果不包含；2：图片无主体\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4078517,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4078515,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.aidc.service.api.client.image.dto.ImageFilterResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回数据结果\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "requestId",
                  "demo": "2132f66217090057194523172e80fa",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078519,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "requestId",
                  "parentId": 4078515,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求唯一ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "success",
                  "demo": "true",
                  "required": true,
                  "paramType": "3",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078520,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4078515,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resMessage",
                  "demo": "success",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078521,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4078515,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回消息\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "extendParams",
                  "demo": "{\"\":\"\"}",
                  "required": false,
                  "paramType": "Object",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078512,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "extendParams",
                  "parentId": 4078511,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"扩展参数备用\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "imageUrl",
                  "demo": "http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4078513,
                  "apiId": "301745",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "imageUrl",
                  "parentId": 4078511,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"图片链接\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/specify/detection\");\nrequest.addApiParameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\");\nrequest.addApiParameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/specify/detection');\n$request->addApiParam('extendParams','{\\\"\\\":\\\"\\\"}');\n$request->addApiParam('imageUrl','http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/specify/detection\");\nrequest.AddApiParameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\");\nrequest.AddApiParameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/specify/detection')\nrequest.add_api_parameter(\"extendParams\", \"{\\\"\\\":\\\"\\\"}\")\nrequest.add_api_parameter(\"imageUrl\", \"http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/specify/detection')\nrequest.add_api_param('extendParams', '{\\\"\\\":\\\"\\\"}')\nrequest.add_api_param('imageUrl', 'http://global-img-cdn.1688.com/img/ibank/O1CN01BLjDeR1k9AcWXOW1R_!!2215463714640-0-cib.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/image/specify/detection' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814124440' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'extendParams=%7B%22%22%3A%22%22%7D' \\\n-d 'imageUrl=http%3A%2F%2Fglobal-img-cdn.1688.com%2Fimg%2Fibank%2FO1CN01BLjDeR1k9AcWXOW1R_%21%212215463714640-0-cib.jpg' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2186,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/specify/detection_response\": {\n    \"code\": \"200\",\n    \"data\": {\n      \"imageStatus\": \"1\"\n    },\n    \"requestId\": \"2132f66217090057194523172e80fa\",\n    \"success\": \"true\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"imageStatus\": \"1\"\n  },\n  \"requestId\": \"2132f66217090057194523172e80fa\",\n  \"success\": \"true\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2186
        },
        "endpointParams": {
          "data": [],
          "id": 2187
        },
        "lastModified": "2024-02-28 18:30:56",
        "parameters": {
          "data": [
            {
              "treeId": 4078512,
              "data": [],
              "children": [],
              "name": "extendParams",
              "id": 2187,
              "type": "Object",
              "required": false,
              "desc": "扩展参数备用"
            },
            {
              "treeId": 4078513,
              "data": [],
              "children": [],
              "name": "imageUrl",
              "id": 2187,
              "type": "String",
              "required": true,
              "desc": "图片链接"
            }
          ],
          "id": 2187
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 788,
        "desc": "针对图片内容进行指定范围内的检测，可过滤特定内容图片。目前支持图片内是否含有工厂介绍相关检测，后续会逐步增加。如需使用请联系我们。",
        "outputParameters": {
          "data": [
            {
              "treeId": 4078516,
              "data": [],
              "children": [],
              "name": "code",
              "id": 2189,
              "type": "Number",
              "required": true,
              "desc": "返回状态，200为成功"
            },
            {
              "treeId": 4078517,
              "data": [],
              "children": [
                {
                  "treeId": 4078518,
                  "data": [],
                  "children": [],
                  "name": "imageStatus",
                  "id": 2189,
                  "type": "String",
                  "required": true,
                  "desc": "0：识别结果命中；1：识别结果不包含；2：图片无主体"
                }
              ],
              "name": "data",
              "id": 2189,
              "type": "Object",
              "required": true,
              "desc": "返回数据结果"
            },
            {
              "treeId": 4078519,
              "data": [],
              "children": [],
              "name": "requestId",
              "id": 2189,
              "type": "String",
              "required": true,
              "desc": "请求唯一ID"
            },
            {
              "treeId": 4078520,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2189,
              "type": "Boolean",
              "required": true,
              "desc": "是否成功"
            },
            {
              "treeId": 4078521,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2189,
              "type": "String",
              "required": true,
              "desc": "返回消息"
            }
          ],
          "id": 2189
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
