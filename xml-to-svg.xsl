<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns:cbml="http://www.cbml.org/ns/1.0"
    xmlns="http://www.w3.org/2000/svg"
    exclude-result-prefixes="xs math"
    version="3.0">
    <!-- ebb: This XSLT is designed to output SVG from information in an XML file.
        We need the SVG namespace to control the output in the XSLT root element:
        see the xmlns="http://www.w3.org/2000/svg" 
        
        The XSLT is reading in XML that has no namespace. 
        (If you are reading from XML in a namespace such as TEI,
        use the xpath-default-namespace="..." to apply it.) 
    -->
    
    <xsl:variable name="x-spacer" select="70"/>
    
    <xsl:variable name="y-spacer" select="30"/>
    
    <xsl:output method="xml" indent="yes"/>
    
    <xsl:variable name="cbml-collection" as="document-node()+" 
        select="collection('xml/?select=*.xml')[base-uri() ! not(contains(., 'cbml-si'))]"/>
    
    <xsl:variable name="site-index" as="document-node()" select="doc('xml/cbml-si.xml')"/>
    
    <xsl:template match="/">
        <xsl:for-each select="$cbml-collection">
            <xsl:variable name="filename" select="current() ! base-uri() ! tokenize(., '/')[last()] ! 
            substring-before(., '.xml')"/>
        <xsl:result-document href="docs/svg/{$filename}.svg">
            
            <svg width="100%" viewBox="0 0 2000 {count(//div[@type='page'])*$y-spacer+70}">
            <desc> SVG created from <xsl:apply-templates select="//title"/></desc>
            
            <g transform="translate(20 50)"> 
                <g class="wholeComic">
                    <!--<xsl:for-each select="//div[@type='page']">
                        <circle cx="{$x-spacer * position()}"
                            cy="{-250}" 
                            r="{count(cbml:panel) * $y-spacer}"
                            fill="#6495ED"
                            stroke="black"
                            stroke-width="2"
                        />
                </xsl:for-each>-->
                    <text>SVG created from <xsl:apply-templates select="//title"/></text>
                    <xsl:comment>Total Pages: <xsl:value-of select="count(//div[@type='page'])"/></xsl:comment>
                <xsl:for-each select="//div[@type='page']">
                    <xsl:variable name="currentPanel" select="position()"/>
                    <g class="panelAmt">
                        <xsl:comment>panelAmt: <xsl:value-of select="count(cbml:panel)"/></xsl:comment>
                        
                        <line 
                            x1="0" x2="{$x-spacer * count(cbml:panel)}"
                            y1="{$y-spacer * $currentPanel}" y2="{$y-spacer * $currentPanel}"
                            style="stroke:rgb(255, 0, 0);stroke-width:15"
                        />
                        <text x="{$x-spacer * count(cbml:panel)+90}" y="{($y-spacer * $currentPanel)+5}"
                            style="text-anchor: middle">
                            Page <xsl:value-of select="position()"/>: <xsl:value-of select="count(cbml:panel)"/> panel(s).
                        </text>
                        
                    </g>
                </xsl:for-each>
                </g>
            </g>
        </svg>  
        </xsl:result-document>
        </xsl:for-each>
        
        <xsl:call-template name="character-charts"/>
    </xsl:template>
    
    <xsl:template name="character-charts">
        <xsl:for-each select="$site-index//list[@sortKey='recurring-characters']/item">
            <xsl:variable name="charName" select="string(name[1])"/>
            <xsl:variable name="charId"   select="string(@xml:id)"/>
            
            <!-- (comic, count) records, sorted chronologically by filename -->
            <xsl:variable name="barData" as="element()*">
                <xsl:for-each select="$cbml-collection">
                    <xsl:sort select="base-uri()"/>
                    <xsl:variable name="count" as="xs:integer"
                        select="count(
                        //cbml:panel[
                        contains(
                        concat(' ', lower-case(normalize-space(@characters)), ' '),
                        concat(' ', lower-case($charName), ' ')
                        )
                        ]
                        )"/>
                    <bar>
                        <title><xsl:value-of select="string(//titleStmt/title[1])"/></title>
                        <file><xsl:value-of select="
                                base-uri() ! tokenize(., '/')[last()] ! substring-before(., '.xml')
                                "/></file>
                        <count><xsl:value-of select="$count"/></count>
                    </bar>
                </xsl:for-each>
            </xsl:variable>
            
            <xsl:result-document href="docs/svg/characters/{$charName}.svg">
                <xsl:call-template name="render-bar-chart">
                    <xsl:with-param name="title"    select="concat($charName, ' — Panel Appearances')"/>
                    <xsl:with-param name="barData"  as="element()*" select="$barData"/>
                </xsl:call-template>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>
    
    <!-- ebb: This is a named template, and it works kind of like a function, accepting data parameters, in this case the 
    <bar>
       <title>....</title>
       <file>... with filename substring before the file extension ...</file>
       <count>number of times character appears in this comic</count>
    </bar>
    -->
    <xsl:template name="render-bar-chart">
        <xsl:param name="title"   as="xs:string"/>
        <xsl:param name="barData" as="element()*"/>
        
        <xsl:variable name="W"       as="xs:integer" select="700"/>
        <xsl:variable name="H"       as="xs:integer" select="400"/>
        <xsl:variable name="chartX"  as="xs:integer" select="80"/>
        <xsl:variable name="chartY"  as="xs:integer" select="50"/>
        <xsl:variable name="chartW"  as="xs:integer" select="600"/>
        <xsl:variable name="chartH"  as="xs:integer" select="250"/>
        
        <xsl:variable name="maxVal"  as="xs:integer"
            select="max((1, $barData/count/xs:integer(.)))"/>
        <xsl:variable name="numBars" as="xs:integer"
            select="max((1, count($barData)))"/>
        <xsl:variable name="slotW"   as="xs:decimal" select="$chartW div $numBars"/>
        <xsl:variable name="barW"    as="xs:decimal" select="$slotW * 0.7"/>
        
        <svg xmlns="http://www.w3.org/2000/svg"
            width="{$W}" height="{$H}" viewBox="0 0 {$W} {$H}">
            <style>
                .bar   { fill: #4682B4; }
                .bar:hover { fill: #B22222; }
                .axis  { stroke: #333; stroke-width: 1; }
                .grid  { stroke: #ccc; stroke-width: 0.5; stroke-dasharray: 2,2; }
                .label { font-family: sans-serif; font-size: 11px; fill: #333; }
                .title { font-family: sans-serif; font-size: 16px; font-weight: bold; fill: #000; }
                .value { font-family: sans-serif; font-size: 10px; fill: #000; text-anchor: middle; }
            </style>
            
            <rect width="{$W}" height="{$H}" fill="white"/>
            <text x="{$W div 2}" y="25" class="title" text-anchor="middle">
                <xsl:value-of select="$title"/>
            </text>
            
            <!-- horizontal grid + y-axis labels -->
            <xsl:for-each select="0 to 5">
                <xsl:variable name="frac" as="xs:decimal" select=". div 5"/>
                <xsl:variable name="yPos" as="xs:decimal"
                    select="$chartY + $chartH - $frac * $chartH"/>
                <line x1="{$chartX}" y1="{$yPos}"
                    x2="{$chartX + $chartW}" y2="{$yPos}" class="grid"/>
                <text x="{$chartX - 5}" y="{$yPos + 4}"
                    class="label" text-anchor="end">
                    <xsl:value-of select="format-number($frac * $maxVal, '0')"/>
                </text>
            </xsl:for-each>
            
            <!-- axes -->
            <line x1="{$chartX}" y1="{$chartY + $chartH}"
                x2="{$chartX + $chartW}" y2="{$chartY + $chartH}" class="axis"/>
            <line x1="{$chartX}" y1="{$chartY}"
                x2="{$chartX}" y2="{$chartY + $chartH}" class="axis"/>
            
            <!-- bars -->
            <xsl:for-each select="$barData">
                <xsl:variable name="i"     as="xs:integer" select="position()"/>
                <xsl:variable name="count" as="xs:integer" select="xs:integer(count)"/>
                <xsl:variable name="barH"  as="xs:decimal"
                    select="($count div $maxVal) * $chartH"/>
                <xsl:variable name="barX"  as="xs:decimal"
                    select="$chartX + ($i - 1) * $slotW + ($slotW - $barW) div 2"/>
                <xsl:variable name="barY"  as="xs:decimal"
                    select="$chartY + $chartH - $barH"/>
                <xsl:variable name="cx"    as="xs:decimal" select="$barX + $barW div 2"/>
                
                <rect x="{$barX}" y="{$barY}" width="{$barW}" height="{$barH}" class="bar">
                    <title><xsl:value-of select="title"/></title>
                </rect>
                
                <text x="{$cx}" y="{$barY - 4}" class="value">
                    <xsl:value-of select="$count"/>
                </text>
                
                <text x="{$cx}" y="{$chartY + $chartH + 15}"
                    class="label" text-anchor="end"
                    transform="rotate(-45 {$cx} {$chartY + $chartH + 15})">
                    <xsl:value-of select="substring(title, 1, 25)"/>
                </text>
            </xsl:for-each>
        </svg>
    </xsl:template>
</xsl:stylesheet>