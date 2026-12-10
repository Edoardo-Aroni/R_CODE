<?xml version="1.0"?><!DOCTYPE pdf PUBLIC "-//big.faceless.org//report" "report-1.1.dtd">
<pdf>
<!-- PTC:BEGIN Variables -->
<#assign footerHeightPTC = 25>
<#assign qrCodeHeight = 75>
<#assign atcudHeight = 11>
<#assign hasQRCode = false>
<#assign hasATCUD = false>
<#if record.custbody_ptl_print_qrcode?has_content && record.custbody_ptl_print_qrcode?string != "">
  <#assign footerHeightPTC = footerHeightPTC + qrCodeHeight>
  <#assign hasQRCode = true>
</#if>
<#if record.custbody_ptl_print_atcud?has_content && record.custbody_ptl_print_atcud != "" && record.custbody_ptl_print_atcud != "0">
  <#assign footerHeightPTC = footerHeightPTC + atcudHeight>
  <#assign hasATCUD = true>
</#if>
<!-- PTC:END Variables -->
<head>
	<link name="NotoSans" type="font" subtype="truetype" src="${nsfont.NotoSans_Regular}" src-bold="${nsfont.NotoSans_Bold}" src-italic="${nsfont.NotoSans_Italic}" src-bolditalic="${nsfont.NotoSans_BoldItalic}" bytes="2" />
	<#if .locale == "zh_CN"><link name="NotoSansCJKsc" type="font" subtype="opentype" src="${nsfont.NotoSansCJKsc_Regular}" src-bold="${nsfont.NotoSansCJKsc_Bold}" bytes="2" />
	<#elseif .locale == "zh_TW"><link name="NotoSansCJKtc" type="font" subtype="opentype" src="${nsfont.NotoSansCJKtc_Regular}" src-bold="${nsfont.NotoSansCJKtc_Bold}" bytes="2" />
	<#elseif .locale == "ja_JP"><link name="NotoSansCJKjp" type="font" subtype="opentype" src="${nsfont.NotoSansCJKjp_Regular}" src-bold="${nsfont.NotoSansCJKjp_Bold}" bytes="2" />
	<#elseif .locale == "ko_KR"><link name="NotoSansCJKkr" type="font" subtype="opentype" src="${nsfont.NotoSansCJKkr_Regular}" src-bold="${nsfont.NotoSansCJKkr_Bold}" bytes="2" />
	<#elseif .locale == "th_TH"><link name="NotoSansThai" type="font" subtype="opentype" src="${nsfont.NotoSansThai_Regular}" src-bold="${nsfont.NotoSansThai_Bold}" bytes="2" />
	</#if>

    <macrolist>
  <macro id="nlheader">
    <table class="header" style="width: 100%;">
      <tr>
        <td width="55%">
          <#if companyInformation.logoUrl?length != 0>
            <img src="${companyInformation.logoUrl}" style="float: left; margin: 0px" />
          </#if>
        </td>
        <td align="right" style="font-size:22px; vertical-align: bottom;">
          <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
            Guia de Consignação
          <#else>
            Albarán
          </#if>
        </td>
      </tr>

      <tr style="margin-top:5px">
        <#if record.entity.id == '10493'>
          <td>Rayner Surgical SL<br/>Calle Castello, N66 Planta 3 Puerta A<br/>Madrid Madrid 28001<br/>Spain<br/><b>NIF:</b> B87630547</td>
          <#else>
            <td>${subsidiary.mainaddress_text}<br/><b>NIF:</b>${subsidiary.federalidnumber}</td>
        </#if>
        
        <td align="right" style="font-size:22px; vertical-align: top;">#${record.tranid}</td>
      </tr>

      <tr>
        <td>
          <table width="100%">
            <tr>
              <td width="35%" style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b>Número EROI:</b>
              </td>
              <td width="65%" style="font-size:8pt; padding:2px 4px 2px 0px;">
                <#if record.entity.id == '10493'>ESB87630547<#else>${subsidiary.custrecord_rsl_eroi_num}</#if>
              </td>
            </tr>
            <tr>
              <td style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b><#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>Telefone:<#else>Teléfono:</#if></b>
              </td>
              <td style="font-size:8pt; padding:2px 4px 2px 0px;">
                <#if record.entity.id == '10493'>910480055<#else>${subsidiary.custrecord_rsl_telephone}</#if>
              </td>
            </tr>
            <#if subsidiary.country != 'Portugal'>
            <tr>
              <td style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b>Fax:</b>
              </td>
              <td style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${subsidiary.fax}
              </td>
            </tr>
            </#if>
            <tr>
              <td style="font-size:8pt; padding:2px 4px 2px 0px;">
                <b>
                  <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
                    E-mail de atendimento<br/>ao cliente:
                  <#else>
                    Correo de atención<br/>al cliente:
                  </#if>
                </b>
              </td>
              <td style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${subsidiary.custrecord_rsl_cs_email_pdf}
              </td>
            </tr>
            <tr>
              <td style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b><#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>Website:<#else>Sitio web:</#if></b>
              </td>
              <td style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${record.custbody_rnr_website}
              </td>
            </tr>
          </table>
        </td>

        <td>
          <table width="100%">
            <tr>
              <td width="33%" align="left" style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b>
                  <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
                    Pedido #
                  <#else>
                    Pedido #
                  </#if>
                </b>
              </td>
              <td width="67%" align="left" style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${salesorder.tranid}
              </td>
            </tr>
            <tr>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b>
                  <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
                    Data do Pedido
                  <#else>
                    Fecha del Pedido
                  </#if>
                </b>
              </td>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${salesorder.trandate}
              </td>
            </tr>
            <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
             <tr>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px;">
                <b>Termos de Entrega</b>
              </td>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px;">
                ${salesorder.terms}
              </td>
             </tr>
            </#if>
            <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
             <tr>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px; white-space:nowrap;">
                <b> Cliente</b>
              </td>
              <td align="left" style="font-size:8pt; padding:2px 4px 2px 0px;">
                <#assign recordType = record.createdfrom.type>
                <#if recordType == 'Transfer Order'>
                  ${record.createdfrom.custbody_br_consignee}
                <#else>
                  ${record.createdfrom.entity}
                </#if>
              </td>
             </tr>
            </#if>
          </table>
        </td>
      </tr>
    </table>
  </macro>

  <macro id="nlfooter">
  <table class="footer" style="width: 100%;">
    <tr>
      <td align="center">&nbsp;</td>
    </tr>

    <tr>
      <td align="center">
        <#if record.entity.id == '10493'>
         <b>Dirección de devolución: Rayner Surgical, SL Rua da Lionesa, 446 G17 Matosinhos 4465-671 Portugal</b>
          <#else>
            <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
              <b>Morada de Devolução: <#list subsidiary.returnaddress_text?split(r"<br />", "r") as sa>${sa} </#list></b>
            <#else>
              <b>Dirección de devolución: <#list subsidiary.returnaddress_text?split(r"<br />", "r") as sa>${sa} </#list></b>
            </#if>
        </#if>
      </td>
    </tr>

    <tr>
      <td align="center">
        <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
          A Propriedade da mercadoria descrita acima não passará ao cliente até que a Rayner tenha recebido o pagamento total.
        <#else>
          La propiedad de la mercancía descrita anteriormente no pasará al cliente hasta que Rayner haya recibido el pago completo.
        </#if>
      </td>
    </tr>

    <tr>
      <td align="center">
        <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
          Os riscos da mercadoria são passados para o cliente na entrega da Rayner para o transportador.
        <#else>
          Los riesgos de la mercancía se transfieren al cliente en la entrega de Rayner al transportista.
        </#if>
      </td>
    </tr>

    <tr>
      <td align="center">
        <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
          Os preços e as especificações estão sujeitas a alterações a qualquer momento sem aviso prévio.
        <#else>
          Los precios y las especificaciones están sujetos a cambios en cualquier momento sin previo aviso.
        </#if>
      </td>
    </tr>

    <tr>
      <td align="center">
        <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
          Nossas condições gerais de contratação estão disponíveis mediante solicitação em nosso site
          <a href="https://www.rayner.com">www.rayner.com</a>
        <#else>
          Nuestras condiciones generales de contratación están disponibles bajo petición en nuestro sitio web
          <a href="https://www.rayner.com">www.rayner.com</a>
        </#if>
      </td>
    </tr>

    <tr>
      <#if record.entity.id == '10493'>
        <td align="center"><b>Sede social:</b> Calle Castello, N66 Planta 3 Puerta A Madrid Madrid 28001 Spain</td>
        <#else>
         <td align="center"><b>Sede social:</b> ${subsidiary.addr1} ${subsidiary.zip} ${subsidiary.city}</td>
      </#if>
    </tr>
    <tr>
      <td>
        <table style="width: 100%;">
          <tr>
            <#if record.entity.id == '10493'>
              <td align="center" style="width: 91%;"><b>NIF:</b> B87630547</td>
              <#else>
              <td align="center" style="width: 91%;"><b>NIF:</b> ${subsidiary.federalidnumber}</td>
            </#if>
            <td align="right" style="width: 9%;"><pagenumber/> of <totalpages/></td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</macro>
</macrolist>

    <style type="text/css">
      * {
		<#if .locale == "zh_CN">font-family: NotoSans, NotoSansCJKsc, sans-serif;
		<#elseif .locale == "zh_TW">font-family: NotoSans, NotoSansCJKtc, sans-serif;
		<#elseif .locale == "ja_JP">font-family: NotoSans, NotoSansCJKjp, sans-serif;
		<#elseif .locale == "ko_KR">font-family: NotoSans, NotoSansCJKkr, sans-serif;
		<#elseif .locale == "th_TH">font-family: NotoSans, NotoSansThai, sans-serif;
		<#else>font-family: NotoSans, sans-serif;
		</#if>
      }
      table { font-size: 9pt; table-layout: fixed; }
      th { font-weight: bold; font-size: 8pt; vertical-align: middle; padding: 5px 6px 3px; background-color: #e3e3e3; color: #333333; }
      td { padding: 4px 6px; }
      td p { align:left }
      b { font-weight: bold; color: #333333; }
      table.header td { padding: 0; font-size: 10pt; }
      table.footer td { padding: 0; font-size: 8pt; }
      table.itemtable th { padding-bottom: 10px; padding-top: 10px; }
      table.body td { padding-top: 2px; }
      td.addressheader { font-size: 8pt; font-weight: bold; padding-top: 6px; padding-bottom: 6px; }
      td.address { padding-top: 0; }
      span.title { font-size: 28pt; }
      span.number { font-size: 16pt; }
      span.itemname { font-weight: bold; line-height: 150%; }
      div.returnform { width: 100%; height: 200pt; page-break-inside: avoid; page-break-after: avoid; }
      hr { border-top: 1px dashed #d3d3d3; width: 100%; color: #ffffff; background-color: #ffffff; height: 1px; }
    </style>
</head>

<body header="nlheader" header-height="23%" footer="nlfooter" footer-height="8%" padding="0.5in 0.3in 0.5in 0.3in" size="A4">
  <table style="width: 100%; margin-top: 0px;">
    <tr>
      <td class="addressheader">
  <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>Enviar a<#else>Enviar a</#if>
</td>
    <!--
<td class="addressheader">
  <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>Faturar a<#else>Facturar a</#if>
</td>
    -->
	</tr>
	<tr>
      <td class="address">
        <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
         <#assign x = record.shippingaddress_text>
         <#escape x as x?html></#escape>
         <#list x?split('<br />') as y>
           <#if y?is_last>
             <#if record.custbody_rnr_custom_ship_country != "">${record.custbody_rnr_custom_ship_country}<#else>${y}</#if>
           <#else>
             ${y}<br/>
           </#if>
         </#list>
         <#else>
           ${record.custbody_pwc_dest_cus_loc}
        </#if>
      </td>
      <!--
      <td class="address">${salesorder.billaddress}<br/>
        <#assign a = salesorder.billingaddress_text>
        <#escape a as a?html></#escape>
        <#list a?split('<br />') as b>
          <#if b?is_last>
            <#if salesorder.custbody_rnr_custom_bill_country != "">${salesorder.custbody_rnr_custom_bill_country}<#else>${b}</#if>
          <#else>
            ${b}<br/>
          </#if>
        </#list>
      </td>
      -->
	</tr>
  </table>
  <table class="body" style="width: 100%; margin-top: 10px;">
    <#assign recordType = record.createdfrom.type>
  <tr>
    <th>
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
        Data Envio
      <#else>
        Fecha de <br />Envío
      </#if>
    </th>
    <th align="center" >
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
        PO Cliente
      <#else>
        PO Cliente
      </#if>
    </th>
    <th></th>
  </tr>
  <tr>
    <td>${record.trandate}</td>
    <#if salesorder.custbodycustomer_po?has_content>
      <td align="center">${salesorder.custbodycustomer_po}</td>
    <#else>
      <td align="center">${salesorder.otherrefnum}</td>
    </#if>
    <td></td>
  </tr>
</table>

<table class="body" style="width: 100%; margin-top: 10px;">
  <tr>
    <th>
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
        NIF
      <#else>
        NIF
      </#if>
    </th>
    <th align="center">
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
        Data Transporte
      <#else>
        Fecha de Transporte
      </#if>
    </th>
    <th align="right">
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
        Código AT
      <#else>
      </#if>
    </th>
  </tr>
  <tr>
    <td>
      <#assign recordType = record.createdfrom.type>
      <#if recordType == 'Transfer Order'>
         ${record.createdfrom.custbody_rnr_customer_nif_transfer}
      <#else>
         <#if record.createdfrom.custbody_rnr_customer_nif_co?has_content>
          ${record.createdfrom.custbody_rnr_customer_nif_co}
         <#else>  
          ${record.createdfrom.custbody_rnr_customer_nif_co2}
         </#if>
      </#if>
    </td>
    <td align="center">${record.custbody_ptl_mvnt_goods_start_date}</td>
    <td align="right">${record.custbody_ptl_at_doc_code_id}</td>
  </tr>
  <tr><td>&nbsp;</td></tr>
</table>

   <#if record.item?has_content>
  <#assign totalqtyshipped = 0>
  <#assign pw = 0>
  <#assign pc = 0>
  <#assign pt = ''>
  <#assign pd = ''>

  <#if record.package?has_content>
    <#list record.package as p>
      <#assign pw += p.packageweight?string("##0.00")?number>
      <#assign pc += 1>
      <#assign pt += p.packagetrackingnumber>
      <#assign pt += ", ">
      <#assign pd += p.packagedescr>
      <#assign pd += ", ">
    </#list>
  </#if>

  <table width="100%" style="table-layout:fixed;">
    <#assign showPT = subsidiary.country == 'Portugal' && record.entity.id != '10493'>

    <tr style="background-color:#e6e6e6;">
  <th align="right" width="7%" style="background-color:#e6e6e6;">
    <#if showPT>Qtd.<br/>Pedida<#else>Cant.<br/>Pedida</#if>
  </th>
  <th align="right" width="8%" style="background-color:#e6e6e6;">
    <#if showPT>Qtd.<br/>Enviada<#else>Cant.<br/>Enviada</#if>
  </th>
  <th align="left" width="20%" style="background-color:#e6e6e6;">
    <#if showPT>Artigo<#else>Artículo</#if>
  </th>
  <th align="left" width="${showPT?string('19%','23%')}" style="background-color:#e6e6e6;">
    <#if showPT>Descrição<#else>Descripción</#if>
  </th>
  <th align="right" width="7%" style="background-color:#e6e6e6;">Unid.</th>
  <th align="left" width="17%" style="background-color:#e6e6e6;">
    <#if showPT>NºSérie/Lote<#else>NºSerie/Lote</#if>
  </th>
  <th align="left" width="${showPT?string('11%','16%')}" style="background-color:#e6e6e6;">
    <#if showPT>Validade<#else>Caducidad</#if>
  </th>
  <#if showPT>
    <th align="right" width="9%" style="background-color:#e6e6e6;">CDM</th>
  </#if>
</tr>

    <#list record.item as i>
  <#if i.inventorydetail?has_content>
    <#assign lot = i.inventorydetail?keep_before(",")>
    <#if lot?has_content>
      <#list i.inventorydetail?split("<br />") as inv>
        <tr>
          <#assign orderline = i.orderline?number>
          <#assign qtyordered = 0>
          <#list salesorder.item as itm>
            <#if itm.line?number == orderline>
              <#assign qtyordered = itm.quantityordered>
            </#if>
          </#list>

          <td align="center" valign="top">
            <#if inv_index == 0>${qtyordered}</#if>
          </td>

          <td align="center" valign="top">
            <#assign d = 0>
            <#assign qTxt = "">
            <#list inv?split("") as char>
              <#if char == "(">
                <#assign d += 1>
              <#elseif char == ")">
                <#assign d += 1>
              <#else>
                <#if d == 1 && (char == "0" || char == "1" || char == "2" || char == "3" || char == "4" || char == "5" || char == "6" || char == "7" || char == "8" || char == "9")>
                  <#assign qTxt += char>
                <#else>
                  <#if d == 3>
                    <#assign qTxt += char>
                  </#if>
                </#if>
              </#if>
            </#list>
            ${qTxt}
            <#assign totalqtyshipped += qTxt?number>
          </td>

          <td align="left" valign="top" style="padding-top:1px; padding-bottom:6px;">
            <span>${i.item}</span>
          </td>

          <td align="left" valign="top" style="padding-top:1px; padding-bottom:6px;">
            ${i.description}
          </td>

          <td align="center" valign="top">${i.unitsdisplay}</td>

          <td align="left" valign="top">${inv?keep_before(",")}</td>

          <td align="left" valign="top">
  <#list i.custcol_acs_expiration_date?split("<br />") as e>
    <#if inv_index == e_index>
      ${e?trim?replace("\\.+$", "", "r")}
    </#if>
  </#list>
</td>
          <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
            <td align="right" valign="top">
              <#if i.custcol_cdm_number_portugal?has_content>${i.custcol_cdm_number_portugal}</#if>
            </td>
          </#if>
        </tr>
      </#list>
      <#if record.custbody_rnr_customer_category == 'Public'
    && i.custcol_rnr_item_customer_rate?? 
    && i.custcol_rnr_item_customer_rate?string?trim != "">

  <#assign itemRateText = i.custcol_rnr_item_customer_rate?string>
  <#assign itemRateClean = itemRateText
    ?replace("€", "")
    ?replace(" ", "")
    ?replace(".", "")
    ?replace(",", ".")
  >

  <#assign itemRate = itemRateClean?number>
  <#assign linePriceNoVat = itemRate * qtyordered>

  <tr>
    <#if showPT>
      <td colspan="6">&nbsp;</td>
      <td colspan="2" align="right" style="font-size:8pt; color:#555; padding-top:0;">
        <b>Preço Sem Iva:</b>
        €${linePriceNoVat?string["#,##0.00"]}
      </td>
    <#else>
      <td colspan="6">&nbsp;</td>
      <td colspan="2" align="right" style="font-size:8pt; color:#555; padding-top:0;">
        <b>Precio Sin Iva:</b>
        €${linePriceNoVat?string["#,##0.00"]}
      </td>
    </#if>
  </tr>

</#if>
    </#if>
  </#if>
</#list>

    <tr>
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
       <td colspan="8">&nbsp;</td></tr>
      <#else>
       <td colspan="7">&nbsp;</td></tr>
      </#if>
    <tr>
      <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
      <td colspan="6">&nbsp;</td>
      <#else>
      <td colspan="5">&nbsp;</td>
      </#if>
      <td align="left" style="white-space:nowrap;">
        <b>
          <#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>
            Qtd. Total Enviada
          <#else>
            Cant. Total Enviada
          </#if>
        </b>
      </td>
      <td align="right"><b>${totalqtyshipped}</b></td>
    </tr>
  </table>
</#if>

<#if subsidiary.country == 'Portugal' && record.entity.id != '10493'>           
<table style="width:100%; margin-top:50px;">
  <tr>
    <td align="center" style="text-align:center; vertical-align:middle; width:100%;">

      <#if hasATCUD>
        ATCUD: ${record.custbody_ptl_print_atcud}<br/>
      </#if>

      <#if hasQRCode>
        <img src="${record.custbody_ptl_print_qrcode}" style="margin-top:4px; margin-bottom:4px; width:30mm; height:30mm;" /><br/>
      </#if>

      ${record.custbody_ptl_print_certificate}<br/>
      Este Documento não serve de fatura

    </td>
  </tr>
</table>
</#if>

</body>
</pdf>