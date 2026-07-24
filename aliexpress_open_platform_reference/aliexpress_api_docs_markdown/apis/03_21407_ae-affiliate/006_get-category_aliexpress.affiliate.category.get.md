# get category

- Category: AE-Affiliate (21407)
- Path: `aliexpress.affiliate.category.get`
- Method: `GET/POST`
- Doc ID: `519`
- Latest update: 2022-03-30 14:50:59
- View count at download: 21884
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21407&path=aliexpress.affiliate.category.get&methodType=GET%2FPOST

## Description

get category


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
| app_signature | String | No | API signature |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resp_result | Object | No | Respond result |
| &nbsp;&nbsp;&nbsp;resp_code | Number | No | Respond status code |
| &nbsp;&nbsp;&nbsp;resp_msg | String | No | Description of the respond status code |
| &nbsp;&nbsp;&nbsp;result | Object | No | Detail of the respond |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;categories | Object[] | No | category |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;category_id | Number | No | Category ID |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;category_name | String | No | Category Name |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;parent_category_id | Number | No | Parent category ID |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;total_result_count | Number | No | Respond result count |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_affiliate_category_get_response": {
 "resp_result": {
 "result": {
 "total_result_count": "111",
 "categories": [
 {
 "parent_category_id": "22222",
 "category_name": "dress",
 "category_id": "111111"
 }
 ]
 },
 "resp_code": "200",
 "resp_msg": "success"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "resp_result": {
 "result": {
 "total_result_count": "111",
 "categories": [
 {
 "parent_category_id": "22222",
 "category_name": "dress",
 "category_id": "111111"
 }
 ]
 },
 "resp_code": "200",
 "resp_msg": "success"
 },
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resp_result",
      "demo": "resp_result",
      "required": false,
      "paramType": "4",
      "mappingValue": "resp_result",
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
          "paramName": "resp_code",
          "demo": "200",
          "required": false,
          "paramType": "2",
          "mappingValue": "response->resp_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4031908,
          "apiId": "300615",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "code",
          "parentId": 4031907,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "int",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Respond status code\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "resp_msg",
          "demo": "success",
          "required": false,
          "paramType": "1",
          "mappingValue": "response->resp_msg",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4031909,
          "apiId": "300615",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "msg",
          "parentId": 4031907,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Description of the respond status code\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "result",
          "demo": "result",
          "required": false,
          "paramType": "4",
          "mappingValue": "response->result",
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
              "paramName": "categories",
              "demo": "category",
              "required": false,
              "paramType": "9",
              "mappingValue": "response->result->categories",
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
                  "paramName": "category_id",
                  "demo": "111111",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "response->result->categories->category_id",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4031912,
                  "apiId": "300615",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryId",
                  "parentId": 4031911,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Category ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "category_name",
                  "demo": "dress",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "response->result->categories->category_name",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4031913,
                  "apiId": "300615",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryName",
                  "parentId": 4031911,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Category Name\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "parent_category_id",
                  "demo": "22222",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "response->result->categories->parent_category_id",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4031914,
                  "apiId": "300615",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "parentCategoryId",
                  "parentId": 4031911,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Parent category ID\"}]"
                }
              ],
              "maxListSize": "",
              "id": 4031911,
              "apiId": "300615",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "categories",
              "parentId": 4031910,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.util.List<com.alibaba.global.traffic.open.gateway.resp.dto.CategoryDTO>",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"category\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "total_result_count",
              "demo": "111",
              "required": false,
              "paramType": "2",
              "mappingValue": "response->result->total_result_count",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4031915,
              "apiId": "300615",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "totalResultCount",
              "parentId": 4031910,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "int",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"Respond result count\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4031910,
          "apiId": "300615",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "result",
          "parentId": 4031907,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.alibaba.global.traffic.open.gateway.resp.result.TrafficCategoryResultDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Detail of the respond\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4031907,
      "apiId": "300615",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.alibaba.global.traffic.open.gateway.resp.ResponseDTO<com.alibaba.global.traffic.open.gateway.resp.result.TrafficCategoryResultDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Respond result\"}]"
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
      "paramName": "app_signature",
      "demo": "aaabbbccc",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4031905,
      "apiId": "300615",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "appSignature",
      "parentId": 4031901,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"API signature\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.affiliate.category.get\");\nrequest.addApiParameter(\"app_signature\", \"aaabbbccc\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.affiliate.category.get');\n$request->addApiParam('app_signature','aaabbbccc');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.affiliate.category.get\");\nrequest.AddApiParameter(\"app_signature\", \"aaabbbccc\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.affiliate.category.get')\nrequest.add_api_parameter(\"app_signature\", \"aaabbbccc\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.affiliate.category.get')\nrequest.add_api_param('app_signature', 'aaabbbccc')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.affiliate.category.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814064066' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'app_signature=aaabbbccc' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 355,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_affiliate_category_get_response\": {\n    \"resp_result\": {\n      \"result\": {\n        \"total_result_count\": \"111\",\n        \"categories\": [\n          {\n            \"parent_category_id\": \"22222\",\n            \"category_name\": \"dress\",\n            \"category_id\": \"111111\"\n          }\n        ]\n      },\n      \"resp_code\": \"200\",\n      \"resp_msg\": \"success\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"resp_result\": {\n    \"result\": {\n      \"total_result_count\": \"111\",\n      \"categories\": [\n        {\n          \"parent_category_id\": \"22222\",\n          \"category_name\": \"dress\",\n          \"category_id\": \"111111\"\n        }\n      ]\n    },\n    \"resp_code\": \"200\",\n    \"resp_msg\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 519,
    "lastModified": "2022-03-30 14:50:59",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 21884,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 519,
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
          "id": 356
        },
        "title": "get category",
        "path": "aliexpress.affiliate.category.get",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resp_result",
                  "demo": "resp_result",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "resp_result",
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
                      "paramName": "resp_code",
                      "demo": "200",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "response->resp_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4031908,
                      "apiId": "300615",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "code",
                      "parentId": 4031907,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "int",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Respond status code\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "resp_msg",
                      "demo": "success",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "response->resp_msg",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4031909,
                      "apiId": "300615",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "msg",
                      "parentId": 4031907,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Description of the respond status code\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "result",
                      "demo": "result",
                      "required": false,
                      "paramType": "4",
                      "mappingValue": "response->result",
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
                          "paramName": "categories",
                          "demo": "category",
                          "required": false,
                          "paramType": "9",
                          "mappingValue": "response->result->categories",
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
                              "paramName": "category_id",
                              "demo": "111111",
                              "required": false,
                              "paramType": "2",
                              "mappingValue": "response->result->categories->category_id",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4031912,
                              "apiId": "300615",
                              "docVisible": false,
                              "paramOrder": "100",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "categoryId",
                              "parentId": 4031911,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.Long",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"Category ID\"}]"
                            },
                            {
                              "serviceParamHttpType": "",
                              "serviceParamType": "1",
                              "hitLog": null,
                              "defaultValue": "",
                              "previewDemo": "",
                              "maxSize": "",
                              "paramName": "category_name",
                              "demo": "dress",
                              "required": false,
                              "paramType": "1",
                              "mappingValue": "response->result->categories->category_name",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4031913,
                              "apiId": "300615",
                              "docVisible": false,
                              "paramOrder": "100",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "categoryName",
                              "parentId": 4031911,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.String",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"Category Name\"}]"
                            },
                            {
                              "serviceParamHttpType": "",
                              "serviceParamType": "1",
                              "hitLog": null,
                              "defaultValue": "",
                              "previewDemo": "",
                              "maxSize": "",
                              "paramName": "parent_category_id",
                              "demo": "22222",
                              "required": false,
                              "paramType": "2",
                              "mappingValue": "response->result->categories->parent_category_id",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4031914,
                              "apiId": "300615",
                              "docVisible": false,
                              "paramOrder": "100",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "parentCategoryId",
                              "parentId": 4031911,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.Long",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"Parent category ID\"}]"
                            }
                          ],
                          "maxListSize": "",
                          "id": 4031911,
                          "apiId": "300615",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "categories",
                          "parentId": 4031910,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.util.List<com.alibaba.global.traffic.open.gateway.resp.dto.CategoryDTO>",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"category\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "total_result_count",
                          "demo": "111",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "response->result->total_result_count",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4031915,
                          "apiId": "300615",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "totalResultCount",
                          "parentId": 4031910,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "int",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"Respond result count\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4031910,
                      "apiId": "300615",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "result",
                      "parentId": 4031907,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.alibaba.global.traffic.open.gateway.resp.result.TrafficCategoryResultDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Detail of the respond\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4031907,
                  "apiId": "300615",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.alibaba.global.traffic.open.gateway.resp.ResponseDTO<com.alibaba.global.traffic.open.gateway.resp.result.TrafficCategoryResultDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Respond result\"}]"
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
                  "paramName": "app_signature",
                  "demo": "aaabbbccc",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4031905,
                  "apiId": "300615",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "appSignature",
                  "parentId": 4031901,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"API signature\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.affiliate.category.get\");\nrequest.addApiParameter(\"app_signature\", \"aaabbbccc\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.affiliate.category.get');\n$request->addApiParam('app_signature','aaabbbccc');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.affiliate.category.get\");\nrequest.AddApiParameter(\"app_signature\", \"aaabbbccc\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.affiliate.category.get')\nrequest.add_api_parameter(\"app_signature\", \"aaabbbccc\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.affiliate.category.get')\nrequest.add_api_param('app_signature', 'aaabbbccc')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.affiliate.category.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814064066' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'app_signature=aaabbbccc' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 355,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_affiliate_category_get_response\": {\n    \"resp_result\": {\n      \"result\": {\n        \"total_result_count\": \"111\",\n        \"categories\": [\n          {\n            \"parent_category_id\": \"22222\",\n            \"category_name\": \"dress\",\n            \"category_id\": \"111111\"\n          }\n        ]\n      },\n      \"resp_code\": \"200\",\n      \"resp_msg\": \"success\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"resp_result\": {\n    \"result\": {\n      \"total_result_count\": \"111\",\n      \"categories\": [\n        {\n          \"parent_category_id\": \"22222\",\n          \"category_name\": \"dress\",\n          \"category_id\": \"111111\"\n        }\n      ]\n    },\n    \"resp_code\": \"200\",\n    \"resp_msg\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 355
        },
        "endpointParams": {
          "data": [],
          "id": 356
        },
        "lastModified": "2022-03-30 14:50:59",
        "parameters": {
          "data": [
            {
              "treeId": 4031905,
              "data": [],
              "children": [],
              "name": "app_signature",
              "id": 356,
              "type": "String",
              "required": false,
              "desc": "API signature"
            }
          ],
          "id": 356
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 21884,
        "desc": "get category",
        "outputParameters": {
          "data": [
            {
              "treeId": 4031907,
              "data": [],
              "children": [
                {
                  "treeId": 4031908,
                  "data": [],
                  "children": [],
                  "name": "resp_code",
                  "id": 576,
                  "type": "Number",
                  "required": false,
                  "desc": "Respond status code"
                },
                {
                  "treeId": 4031909,
                  "data": [],
                  "children": [],
                  "name": "resp_msg",
                  "id": 576,
                  "type": "String",
                  "required": false,
                  "desc": "Description of the respond status code"
                },
                {
                  "treeId": 4031910,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4031911,
                      "data": [],
                      "children": [
                        {
                          "treeId": 4031912,
                          "data": [],
                          "children": [],
                          "name": "category_id",
                          "id": 576,
                          "type": "Number",
                          "required": false,
                          "desc": "Category ID"
                        },
                        {
                          "treeId": 4031913,
                          "data": [],
                          "children": [],
                          "name": "category_name",
                          "id": 576,
                          "type": "String",
                          "required": false,
                          "desc": "Category Name"
                        },
                        {
                          "treeId": 4031914,
                          "data": [],
                          "children": [],
                          "name": "parent_category_id",
                          "id": 576,
                          "type": "Number",
                          "required": false,
                          "desc": "Parent category ID"
                        }
                      ],
                      "name": "categories",
                      "id": 576,
                      "type": "Object[]",
                      "required": false,
                      "desc": "category"
                    },
                    {
                      "treeId": 4031915,
                      "data": [],
                      "children": [],
                      "name": "total_result_count",
                      "id": 576,
                      "type": "Number",
                      "required": false,
                      "desc": "Respond result count"
                    }
                  ],
                  "name": "result",
                  "id": 576,
                  "type": "Object",
                  "required": false,
                  "desc": "Detail of the respond"
                }
              ],
              "name": "resp_result",
              "id": 576,
              "type": "Object",
              "required": false,
              "desc": "Respond result"
            }
          ],
          "id": 576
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
