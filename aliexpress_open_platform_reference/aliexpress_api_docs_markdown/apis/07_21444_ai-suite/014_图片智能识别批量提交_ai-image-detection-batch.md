# 图片智能识别批量提交

- Category: AI Suite (21444)
- Path: `/ai/image/detection/batch`
- Method: `GET/POST`
- Doc ID: `1555`
- Latest update: 2024-01-15 11:23:14
- View count at download: 801
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fimage%2Fdetection%2Fbatch&methodType=GET%2FPOST

## Description

帮助万级商品，自动识别与分流。智能筛选出，带有：文字、色块、特殊名称、半透明元素等的图片。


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
| imageDetectRequestList | Object[] | Yes | 请求DTO列表 |
| &nbsp;&nbsp;&nbsp;objectDetectElements | Number[] | No | 检测商品主体上的范围：（非必填但和non_object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=含字色块） |
| &nbsp;&nbsp;&nbsp;nonObjectDetectElements | Number[] | No | 检测非商品主体的背景范围：（非必填但和object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=牛皮癣） |
| &nbsp;&nbsp;&nbsp;requestBizId | String | No | 每张URL的BizID（请求唯一UUID标识）（非必填） |
| &nbsp;&nbsp;&nbsp;imageUrl | String | Yes | 图片URL |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resCode | Number | Yes | 返回码，200为成功 |
| data | Object | Yes | 返回值JSON，taskId为生成的任务ID，可用于轮询提交结果 |
| requestId | String | Yes | 请求唯一ID |
| success | Boolean | Yes | 是否成功 |
| resMessage | String | Yes | 返回message |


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
 "/ai/image/detection/batch_response": {
 "data": {
 "usage": 0,
 "taskId": "c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932"
 },
 "requestId": "212cdf3216977940947813371ef28c",
 "success": "true",
 "resCode": "200",
 "resMessage": "invalid input"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "data": {
 "usage": 0,
 "taskId": "c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932"
 },
 "requestId": "212cdf3216977940947813371ef28c",
 "success": "true",
 "resCode": "200",
 "resMessage": "invalid input",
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
      "paramName": "resCode",
      "demo": "200",
      "required": true,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4136349,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4136348,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回码，200为成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "{   \"usage\": 0,   \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\" }",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4136350,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4136348,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Object",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回值JSON，taskId为生成的任务ID，可用于轮询提交结果\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "requestId",
      "demo": "212cdf3216977940947813371ef28c",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4136351,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "requestId",
      "parentId": 4136348,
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
      "id": 4136352,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4136348,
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
      "demo": "invalid input",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4136353,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4136348,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回message\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "imageDetectRequestList",
      "demo": "[{\"objectDetectElements\":[1,2,3,4],\"imageUrl\":\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\",\"bizId\":\"1\",\"class\":\"com.aidc.service.api.client.image.dto.ImageDetectRequest\",\"nonObjectDetectElements\":[1,2,3,4]}]",
      "required": true,
      "paramType": "Object[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "objectDetectElements",
          "demo": "[1,2,3,4]",
          "required": false,
          "paramType": "Number[]",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4136343,
          "apiId": "302982",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "objectDetectElements",
          "parentId": 4136342,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.List<java.lang.Integer>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"检测商品主体上的范围：（非必填但和non_object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=含字色块）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "nonObjectDetectElements",
          "demo": "[1,2,3,4]",
          "required": false,
          "paramType": "Number[]",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4136344,
          "apiId": "302982",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "nonObjectDetectElements",
          "parentId": 4136342,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.List<java.lang.Integer>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"检测非商品主体的背景范围：（非必填但和object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=牛皮癣）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "requestBizId",
          "demo": "1234",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4136345,
          "apiId": "302982",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "requestBizId",
          "parentId": 4136342,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"  每张URL的BizID（请求唯一UUID标识）（非必填）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "imageUrl",
          "demo": "https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4136346,
          "apiId": "302982",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "imageUrl",
          "parentId": 4136342,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"图片URL\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4136342,
      "apiId": "302982",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "imageDetectRequestList",
      "parentId": 4136341,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.List<com.aidc.service.api.client.image.dto.ImageDetectRequest>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求DTO列表\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/detection/batch\");\nrequest.addApiParameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/detection/batch');\n$request->addApiParam('imageDetectRequestList','[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/detection/batch\");\nrequest.AddApiParameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/detection/batch')\nrequest.add_api_parameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/detection/batch')\nrequest.add_api_param('imageDetectRequestList', '[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/image/detection/batch' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814125556' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageDetectRequestList=%5B%7B%22objectDetectElements%22%3A%5B%22%5B1%2C2%2C3%2C4%5D%22%2C%22%5B1%2C2%2C3%2C4%5D%22%5D%2C%22imageUrl%22%3A%22https%3A%2F%2Fqingguo-data.oss-cn-shanghai.aliyuncs.com%2Fdiffusion%2Ftemp%2Ftt074.webp%22%2C%22nonObjectDetectElements%22%3A%5B%22%5B1%2C2%2C3%2C4%5D%22%2C%22%5B1%2C2%2C3%2C4%5D%22%5D%2C%22requestBizId%22%3A%221234%22%7D%5D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2166,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/detection/batch_response\": {\n    \"data\": {\n      \"usage\": 0,\n      \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\"\n    },\n    \"requestId\": \"212cdf3216977940947813371ef28c\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"invalid input\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"usage\": 0,\n    \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\"\n  },\n  \"requestId\": \"212cdf3216977940947813371ef28c\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"invalid input\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1555,
    "lastModified": "2024-01-15 11:23:14",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 801,
    "authType": 0,
    "apiList": [
      {
        "chargeable": true,
        "method": "GET/POST",
        "docId": 1555,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "rate limit exceed",
              "code": "501",
              "data": [],
              "solution": "当前接口达到限流，请联系我们调整限流值。",
              "id": 2168
            },
            {
              "codeDesc": "invalid input",
              "code": "700",
              "data": [],
              "solution": "入参中存在不符合要求的输入； resMessage会返回详细的不符合要求的字段信息。",
              "id": 2168
            },
            {
              "codeDesc": "model failed",
              "code": "801",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2168
            },
            {
              "codeDesc": "tpp url error",
              "code": "900",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2168
            },
            {
              "codeDesc": "content has sensitive data, please try other input",
              "code": "1000",
              "data": [],
              "solution": "入参中存在未通过安全风控检测的内容，请更换输入内容再尝试。",
              "id": 2168
            },
            {
              "codeDesc": "content control failed, please retry",
              "code": "1001",
              "data": [],
              "solution": "风控检测调用异常，可再重试调用。",
              "id": 2168
            },
            {
              "codeDesc": "content risk filter failed, please contact us",
              "code": "1002",
              "data": [],
              "solution": "系统调用异常，请联系我们排查。",
              "id": 2168
            }
          ],
          "id": 2168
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
          "id": 2167
        },
        "title": "图片智能识别批量提交",
        "path": "/ai/image/detection/batch",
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
                  "paramName": "resCode",
                  "demo": "200",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4136349,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4136348,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回码，200为成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "{   \"usage\": 0,   \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\" }",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4136350,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4136348,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Object",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回值JSON，taskId为生成的任务ID，可用于轮询提交结果\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "requestId",
                  "demo": "212cdf3216977940947813371ef28c",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4136351,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "requestId",
                  "parentId": 4136348,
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
                  "id": 4136352,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4136348,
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
                  "demo": "invalid input",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4136353,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4136348,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回message\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "imageDetectRequestList",
                  "demo": "[{\"objectDetectElements\":[1,2,3,4],\"imageUrl\":\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\",\"bizId\":\"1\",\"class\":\"com.aidc.service.api.client.image.dto.ImageDetectRequest\",\"nonObjectDetectElements\":[1,2,3,4]}]",
                  "required": true,
                  "paramType": "Object[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "objectDetectElements",
                      "demo": "[1,2,3,4]",
                      "required": false,
                      "paramType": "Number[]",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4136343,
                      "apiId": "302982",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "objectDetectElements",
                      "parentId": 4136342,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.List<java.lang.Integer>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"检测商品主体上的范围：（非必填但和non_object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=含字色块）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "nonObjectDetectElements",
                      "demo": "[1,2,3,4]",
                      "required": false,
                      "paramType": "Number[]",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4136344,
                      "apiId": "302982",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "nonObjectDetectElements",
                      "parentId": 4136342,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.List<java.lang.Integer>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"检测非商品主体的背景范围：（非必填但和object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=牛皮癣）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "requestBizId",
                      "demo": "1234",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4136345,
                      "apiId": "302982",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "requestBizId",
                      "parentId": 4136342,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"  每张URL的BizID（请求唯一UUID标识）（非必填）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "imageUrl",
                      "demo": "https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4136346,
                      "apiId": "302982",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "imageUrl",
                      "parentId": 4136342,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"图片URL\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4136342,
                  "apiId": "302982",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "imageDetectRequestList",
                  "parentId": 4136341,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.List<com.aidc.service.api.client.image.dto.ImageDetectRequest>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求DTO列表\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/detection/batch\");\nrequest.addApiParameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/detection/batch');\n$request->addApiParam('imageDetectRequestList','[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/detection/batch\");\nrequest.AddApiParameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/detection/batch')\nrequest.add_api_parameter(\"imageDetectRequestList\", \"[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/detection/batch')\nrequest.add_api_param('imageDetectRequestList', '[{\\\"objectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"imageUrl\\\":\\\"https://qingguo-data.oss-cn-shanghai.aliyuncs.com/diffusion/temp/tt074.webp\\\",\\\"nonObjectDetectElements\\\":[\\\"[1,2,3,4]\\\",\\\"[1,2,3,4]\\\"],\\\"requestBizId\\\":\\\"1234\\\"}]')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/image/detection/batch' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814125556' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageDetectRequestList=%5B%7B%22objectDetectElements%22%3A%5B%22%5B1%2C2%2C3%2C4%5D%22%2C%22%5B1%2C2%2C3%2C4%5D%22%5D%2C%22imageUrl%22%3A%22https%3A%2F%2Fqingguo-data.oss-cn-shanghai.aliyuncs.com%2Fdiffusion%2Ftemp%2Ftt074.webp%22%2C%22nonObjectDetectElements%22%3A%5B%22%5B1%2C2%2C3%2C4%5D%22%2C%22%5B1%2C2%2C3%2C4%5D%22%5D%2C%22requestBizId%22%3A%221234%22%7D%5D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2166,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/detection/batch_response\": {\n    \"data\": {\n      \"usage\": 0,\n      \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\"\n    },\n    \"requestId\": \"212cdf3216977940947813371ef28c\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"invalid input\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"usage\": 0,\n    \"taskId\": \"c5c1f4a8-8ee1-47f8-ac49-ea5d2ed4b932\"\n  },\n  \"requestId\": \"212cdf3216977940947813371ef28c\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"invalid input\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2166
        },
        "endpointParams": {
          "data": [],
          "id": 2167
        },
        "lastModified": "2024-01-15 11:23:14",
        "parameters": {
          "data": [
            {
              "treeId": 4136342,
              "data": [],
              "children": [
                {
                  "treeId": 4136343,
                  "data": [],
                  "children": [],
                  "name": "objectDetectElements",
                  "id": 2167,
                  "type": "Number[]",
                  "required": false,
                  "desc": "检测商品主体上的范围：（非必填但和non_object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=含字色块）"
                },
                {
                  "treeId": 4136344,
                  "data": [],
                  "children": [],
                  "name": "nonObjectDetectElements",
                  "id": 2167,
                  "type": "Number[]",
                  "required": false,
                  "desc": "检测非商品主体的背景范围：（非必填但和object_detect_elements不可同为空）1=半透明元素；2=特殊名称；3=文字；4=牛皮癣）"
                },
                {
                  "treeId": 4136345,
                  "data": [],
                  "children": [],
                  "name": "requestBizId",
                  "id": 2167,
                  "type": "String",
                  "required": false,
                  "desc": "  每张URL的BizID（请求唯一UUID标识）（非必填）"
                },
                {
                  "treeId": 4136346,
                  "data": [],
                  "children": [],
                  "name": "imageUrl",
                  "id": 2167,
                  "type": "String",
                  "required": true,
                  "desc": "图片URL"
                }
              ],
              "name": "imageDetectRequestList",
              "id": 2167,
              "type": "Object[]",
              "required": true,
              "desc": "请求DTO列表"
            }
          ],
          "id": 2167
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 801,
        "desc": "帮助万级商品，自动识别与分流。智能筛选出，带有：文字、色块、特殊名称、半透明元素等的图片。",
        "outputParameters": {
          "data": [
            {
              "treeId": 4136349,
              "data": [],
              "children": [],
              "name": "resCode",
              "id": 2169,
              "type": "Number",
              "required": true,
              "desc": "返回码，200为成功"
            },
            {
              "treeId": 4136350,
              "data": [],
              "children": [],
              "name": "data",
              "id": 2169,
              "type": "Object",
              "required": true,
              "desc": "返回值JSON，taskId为生成的任务ID，可用于轮询提交结果"
            },
            {
              "treeId": 4136351,
              "data": [],
              "children": [],
              "name": "requestId",
              "id": 2169,
              "type": "String",
              "required": true,
              "desc": "请求唯一ID"
            },
            {
              "treeId": 4136352,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2169,
              "type": "Boolean",
              "required": true,
              "desc": "是否成功"
            },
            {
              "treeId": 4136353,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2169,
              "type": "String",
              "required": true,
              "desc": "返回message"
            }
          ],
          "id": 2169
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
