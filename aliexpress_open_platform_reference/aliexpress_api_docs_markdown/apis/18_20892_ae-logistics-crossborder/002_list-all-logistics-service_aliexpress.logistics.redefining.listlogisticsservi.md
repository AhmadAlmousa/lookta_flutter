# List all logistics service

- Category: AE-logistics-crossborder (20892)
- Path: `aliexpress.logistics.redefining.listlogisticsservice`
- Method: `GET/POST`
- Doc ID: `486`
- Latest update: 2022-03-29 17:31:01
- View count at download: 8675
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20892&path=aliexpress.logistics.redefining.listlogisticsservice&methodType=GET%2FPOST

## Description

Logistics service returns by the API is different from Online Logistics Service.Logistics service returns by the API is used to set freight template or add tracking detail and can not be used for online shipping.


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
| result_list | Object[] | No | Output parameter |
| &nbsp;&nbsp;&nbsp;recommend_order | Number | No | Recommended order for display |
| &nbsp;&nbsp;&nbsp;tracking_no_regex | String | No | Rule for checking logistics tracking number, in regular expression |
| &nbsp;&nbsp;&nbsp;min_process_day | Number | No | Minimum duration for processing |
| &nbsp;&nbsp;&nbsp;logistics_company | String | No | Name of the logistics company |
| &nbsp;&nbsp;&nbsp;max_process_day | Number | No | Maximum duration for processing |
| &nbsp;&nbsp;&nbsp;display_name | String | No | Displayed name of the logistics service |
| &nbsp;&nbsp;&nbsp;service_name | String | No | Logistics service key (logistics service name actually selected by the user for goods delivery) |
| error_desc | String | No | error message |
| result_success | Boolean | No | If success=true, the return succeeds, or it fails |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_logistics_redefining_listlogisticsservice_response": {
 "error_desc": "System error",
 "result_list": [
 {
 "recommend_order": "11",
 "tracking_no_regex": "^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$",
 "max_process_day": "5",
 "service_name": "CPAM",
 "logistics_company": "CPAM",
 "min_process_day": "1",
 "display_name": "China Post Registered Air Mail"
 }
 ],
 "result_success": "true"
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "error_desc": "System error",
 "result_list": [
 {
 "recommend_order": "11",
 "tracking_no_regex": "^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$",
 "max_process_day": "5",
 "service_name": "CPAM",
 "logistics_company": "CPAM",
 "min_process_day": "1",
 "display_name": "China Post Registered Air Mail"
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
      "demo": "As follows\t",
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
          "paramName": "recommend_order",
          "demo": "11",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->result_list->recommend_order",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050102,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "recommendOrder",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"推荐显示排序\"},{\"en_US\":\"Recommended order for display\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "tracking_no_regex",
          "demo": "^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->tracking_no_regex",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050103,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "trackingNoRegex",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"物流追踪号码校验规则，采用正则表达\"},{\"en_US\":\"Rule for checking logistics tracking number, in regular expression\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "min_process_day",
          "demo": "1",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->result_list->min_process_day",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050104,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "minProcessDay",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"最小处理时间\"},{\"en_US\":\"Minimum duration for processing\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "logistics_company",
          "demo": "CPAM",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->logistics_company",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050105,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "logisticsCompany",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"物流公司\"},{\"en_US\":\"Name of the logistics company\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "max_process_day",
          "demo": "5",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->result_list->max_process_day",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050106,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "maxProcessDay",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"最大处理时间\"},{\"en_US\":\"Maximum duration for processing\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "display_name",
          "demo": "China Post Registered Air Mail",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->display_name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050107,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "displayName",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"展示名称\"},{\"en_US\":\"Displayed name of the logistics service\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "service_name",
          "demo": "CPAM",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->service_name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4050108,
          "apiId": "301149",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "serviceName",
          "parentId": 4050101,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"物流服务key\"},{\"en_US\":\"Logistics service key (logistics service name actually selected by the user for goods delivery)\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4050101,
      "apiId": "301149",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "result",
      "parentId": 4050100,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.List<com.alibaba.intl.ae.biz.aeop.share.dataobject.logistics.AeopLogisticsServiceResult>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"Output parameter\"}]"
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
      "id": 4050109,
      "apiId": "301149",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorDesc",
      "parentId": 4050100,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"error description\"},{\"en_US\":\"error message\"}]"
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
      "id": 4050110,
      "apiId": "301149",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4050100,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"success\"},{\"en_US\":\"If success=true, the return succeeds, or it fails\"}]"
    }
  ],
  "input": [],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.listlogisticsservice\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.listlogisticsservice');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.listlogisticsservice\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.listlogisticsservice')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.listlogisticsservice')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.logistics.redefining.listlogisticsservice' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814413035' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
      "lang": "CURL"
    }
  ],
  "id": 88,
  "complexResponseCode": "{\n  \"aliexpress_logistics_redefining_listlogisticsservice_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"recommend_order\": \"11\",\n        \"tracking_no_regex\": \"^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$\",\n        \"max_process_day\": \"5\",\n        \"service_name\": \"CPAM\",\n        \"logistics_company\": \"CPAM\",\n        \"min_process_day\": \"1\",\n        \"display_name\": \"China Post Registered Air Mail\"\n      }\n    ],\n    \"result_success\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"recommend_order\": \"11\",\n      \"tracking_no_regex\": \"^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$\",\n      \"max_process_day\": \"5\",\n      \"service_name\": \"CPAM\",\n      \"logistics_company\": \"CPAM\",\n      \"min_process_day\": \"1\",\n      \"display_name\": \"China Post Registered Air Mail\"\n    }\n  ],\n  \"result_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 486,
    "lastModified": "2022-03-29 17:31:01",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 8675,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 486,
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
          "id": 89
        },
        "title": "List all logistics service",
        "path": "aliexpress.logistics.redefining.listlogisticsservice",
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
                  "demo": "As follows\t",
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
                      "paramName": "recommend_order",
                      "demo": "11",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->result_list->recommend_order",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050102,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "recommendOrder",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"推荐显示排序\"},{\"en_US\":\"Recommended order for display\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "tracking_no_regex",
                      "demo": "^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->tracking_no_regex",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050103,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "trackingNoRegex",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"物流追踪号码校验规则，采用正则表达\"},{\"en_US\":\"Rule for checking logistics tracking number, in regular expression\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "min_process_day",
                      "demo": "1",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->result_list->min_process_day",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050104,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "minProcessDay",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"最小处理时间\"},{\"en_US\":\"Minimum duration for processing\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "logistics_company",
                      "demo": "CPAM",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->logistics_company",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050105,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "logisticsCompany",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"物流公司\"},{\"en_US\":\"Name of the logistics company\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "max_process_day",
                      "demo": "5",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->result_list->max_process_day",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050106,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "maxProcessDay",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"最大处理时间\"},{\"en_US\":\"Maximum duration for processing\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "display_name",
                      "demo": "China Post Registered Air Mail",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->display_name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050107,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "displayName",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"展示名称\"},{\"en_US\":\"Displayed name of the logistics service\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "service_name",
                      "demo": "CPAM",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->service_name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4050108,
                      "apiId": "301149",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "serviceName",
                      "parentId": 4050101,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"物流服务key\"},{\"en_US\":\"Logistics service key (logistics service name actually selected by the user for goods delivery)\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4050101,
                  "apiId": "301149",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "result",
                  "parentId": 4050100,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.List<com.alibaba.intl.ae.biz.aeop.share.dataobject.logistics.AeopLogisticsServiceResult>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"Output parameter\"}]"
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
                  "id": 4050109,
                  "apiId": "301149",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorDesc",
                  "parentId": 4050100,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"error description\"},{\"en_US\":\"error message\"}]"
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
                  "id": 4050110,
                  "apiId": "301149",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4050100,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"success\"},{\"en_US\":\"If success=true, the return succeeds, or it fails\"}]"
                }
              ],
              "input": [],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.listlogisticsservice\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.listlogisticsservice');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.listlogisticsservice\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.listlogisticsservice')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.listlogisticsservice')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.logistics.redefining.listlogisticsservice' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814413035' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
                  "lang": "CURL"
                }
              ],
              "id": 88,
              "complexResponseCode": "{\n  \"aliexpress_logistics_redefining_listlogisticsservice_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"recommend_order\": \"11\",\n        \"tracking_no_regex\": \"^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$\",\n        \"max_process_day\": \"5\",\n        \"service_name\": \"CPAM\",\n        \"logistics_company\": \"CPAM\",\n        \"min_process_day\": \"1\",\n        \"display_name\": \"China Post Registered Air Mail\"\n      }\n    ],\n    \"result_success\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"recommend_order\": \"11\",\n      \"tracking_no_regex\": \"^[a-zA-z]{2}[A-Za-z0-9]{9}[a-zA-z]{2}$\",\n      \"max_process_day\": \"5\",\n      \"service_name\": \"CPAM\",\n      \"logistics_company\": \"CPAM\",\n      \"min_process_day\": \"1\",\n      \"display_name\": \"China Post Registered Air Mail\"\n    }\n  ],\n  \"result_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 88
        },
        "endpointParams": {
          "data": [],
          "id": 89
        },
        "lastModified": "2022-03-29 17:31:01",
        "parameters": {
          "data": [],
          "id": null
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 8675,
        "desc": "Logistics service returns by the API is different from Online Logistics Service.Logistics service returns by the API is used to set freight template or add tracking detail and can not be used for online shipping.",
        "outputParameters": {
          "data": [
            {
              "treeId": 4050101,
              "data": [],
              "children": [
                {
                  "treeId": 4050102,
                  "data": [],
                  "children": [],
                  "name": "recommend_order",
                  "id": 548,
                  "type": "Number",
                  "required": false,
                  "desc": "Recommended order for display"
                },
                {
                  "treeId": 4050103,
                  "data": [],
                  "children": [],
                  "name": "tracking_no_regex",
                  "id": 548,
                  "type": "String",
                  "required": false,
                  "desc": "Rule for checking logistics tracking number, in regular expression"
                },
                {
                  "treeId": 4050104,
                  "data": [],
                  "children": [],
                  "name": "min_process_day",
                  "id": 548,
                  "type": "Number",
                  "required": false,
                  "desc": "Minimum duration for processing"
                },
                {
                  "treeId": 4050105,
                  "data": [],
                  "children": [],
                  "name": "logistics_company",
                  "id": 548,
                  "type": "String",
                  "required": false,
                  "desc": "Name of the logistics company"
                },
                {
                  "treeId": 4050106,
                  "data": [],
                  "children": [],
                  "name": "max_process_day",
                  "id": 548,
                  "type": "Number",
                  "required": false,
                  "desc": "Maximum duration for processing"
                },
                {
                  "treeId": 4050107,
                  "data": [],
                  "children": [],
                  "name": "display_name",
                  "id": 548,
                  "type": "String",
                  "required": false,
                  "desc": "Displayed name of the logistics service"
                },
                {
                  "treeId": 4050108,
                  "data": [],
                  "children": [],
                  "name": "service_name",
                  "id": 548,
                  "type": "String",
                  "required": false,
                  "desc": "Logistics service key (logistics service name actually selected by the user for goods delivery)"
                }
              ],
              "name": "result_list",
              "id": 548,
              "type": "Object[]",
              "required": false,
              "desc": "Output parameter"
            },
            {
              "treeId": 4050109,
              "data": [],
              "children": [],
              "name": "error_desc",
              "id": 548,
              "type": "String",
              "required": false,
              "desc": "error message"
            },
            {
              "treeId": 4050110,
              "data": [],
              "children": [],
              "name": "result_success",
              "id": 548,
              "type": "Boolean",
              "required": false,
              "desc": "If success=true, the return succeeds, or it fails"
            }
          ],
          "id": 548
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
