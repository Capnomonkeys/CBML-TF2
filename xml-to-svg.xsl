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
            <svg width="100%">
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
        
        
        
        <xsl:for-each select="$site-index//list[@sortKey='recurring-characters']/item">
            
        </xsl:for-each>
    </xsl:template>
</xsl:stylesheet>