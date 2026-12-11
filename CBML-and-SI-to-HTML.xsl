<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns:cbml="http://www.cbml.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml"
    version="3.0">
    <!-- ebb: I added back the xs: for casting to strings, dates, etc. -->
    
    <!--2026-12-10: TO ADD: More character data in sidenav for reading view pages + the SVG constructions for character pages. -->
    
    <xsl:output method="xhtml" html-version="5" omit-xml-declaration="yes" 
        include-content-type="no" indent="yes"/>
    
    <!-- COLLECTION VARIABLE: this one is excluding the site index file that's in the same directory. 
        You don't need the @as attribute, but it's best practice to use it, to indicate what kind of content
        this variable is storing: This one indicates it's storing one or more document-nodes for a collection of XML documents.
    -->
    <xsl:variable name="cbml-collection" as="document-node()+" 
        select="collection('xml/?select=*.xml')[base-uri() ! not(contains(., 'cbml-si'))]"/>
    
    <!-- ebb: Make sure there are no extra spaces inside the collection(' ') variable.   -->
    
   <xsl:variable name="site-index" as="document-node()" select="doc('xml/cbml-si.xml')"/>
 
    <!--<xsl:variable name="webComic-urlString" as="xs:string" select="'https://www.teamfortress.com/war/'"/>-->
    <!--For encoding comic view.-->
    
   <!-- ____WHAT THIS XSLT STYLESHEET DOES________ -->
    <!--ebb: This is designed to process a collection of XML files and:
        * Make separate reading view HTML files, one for each XML document
        * Output a table of contents with links to each output HTML file
        * Ultimately, also reach into a separate "site index" XML file that stores distinct identifiers
        
        As of Monday 2026-11-16, it is outputting a linked table of contents, and separate HTML files.
        This demonstrates the use of <xsl:result-document> to create a new HTML file as output
        as you are processing each of your XML input files.-->
    <!-- We'll proceed on Wednesday 11-18 to process references to the special cbml-si. xml Site Index file. -->
    <!-- ____________________________________ -->
    
   
   <xsl:template match="/">
       
       <!-- **********Table of Contents as Distinct HTML Page.*******************
          ebb: We're creating ONE separate page here for a table of contents on the website
           that links out to the reading view HTML files.
           We should configure a special <xsl:result document> output here to store this one special
       linked table of contents file.  
       NOTES: <xsl:result document> lets you indicate your file storage destination filepath!
   
       * Define that filepath in relation to where you save your XSLT file: XSLT will look there to store the output.
       Any and all HTML output is going into our docs/ directory. 
       Here we save exactly one file named toc.html into docs/ .
       * When you use <xsl:result-document> you do not need or want to set an Output file in the oXygen XSLT window.
       
       ****************************************************************************
       -->
       <xsl:result-document href="docs/xslt-out/toc.html">
       <html>
           <head>
               <title>Table of Contents for the Team Fortress Reading View</title>
               <link rel="stylesheet" type="text/css" href="../style.css"/> 
               <link rel="stylesheet" type="text/css" href="tf2style.css"/> 
               <link rel="icon" type="image/png" href="../materials/tflogoblue.png"/>
           </head>
           <body>
               <img src="../materials/TF2-logo.png" style="mainLogo"/>
               <nav class = "center">
                   <a href="../index.html">Home</a> | <a href="toc.html">CBML Visualized</a> | <a href="../characters.html">Characters / Stats</a> | <a href="../code.html">Code Examples</a>
               </nav>
               <h1>Table of Contents</h1>
                   
                 <ol style="toc">     
                    <xsl:apply-templates select="$cbml-collection//titleStmt/title" mode="tocPage">
                        <xsl:sort select="base-uri()! tokenize(.,'/')[last()]"/>
                    </xsl:apply-templates>
                     <!-- Look for our matching modal template rule for titleStmt/title
                         We'll process these to construct direct links to each file in our
                         reading view. 
                     -->  
                 </ol>
               
           </body>
       </html>
    </xsl:result-document>
            <!-- _____SPECIAL PROCESSING TO OUTPUT A NEW HTML FILE FOR EACH XML FILE (EXCEPT THE SITE INDEX) __________-->
            <!-- ebb: Here, we apply xsl:for-each in order to process the collection of files (except the site index)
            to output a new HTML "result document" for each XML document node. 
            
            When we call "current()" in XSLT, we return info about the specific node that is 
            NOW being processed. Each individual node will have its own filename, which we pick up with
            base-uri(). 
            -->
            <!-- ____________________________________________________________________ -->
            <xsl:for-each select="$cbml-collection">
                <!--<xsl:sort select="base-uri()! tokenize(.,'/')[last()]"/>-->
                <xsl:variable name="currentFile" as="document-node()" select="current()"/>
                <xsl:variable name="filename" select="current() ! base-uri() ! tokenize(., '/')[last()] ! 
                    substring-before(., '.xml')"/>
                <xsl:result-document href="docs/xslt-out/{$filename}.html">
                    <html>
                        <head><title><xsl:apply-templates 
                                    select="descendant::titleStmt/title" mode="titleLine"/></title>
                            <link rel="stylesheet" type="text/css" href="../style.css"/> 
                            <link rel="stylesheet" type="text/css" href="tf2style.css"/> 
                            <link rel="icon" type="image/png" href="../materials/tflogoblue.png"/>
                        </head>
                        <body>
                            <img src="../materials/TF2-logo.png" style="mainLogo"/>
                            <nav class = "center">
                                <a href="../index.html">Home</a> | <a href="toc.html">CBML Visualized</a> | <a href="../characters.html">Characters / Stats</a> | <a href="../code.html">Code Examples</a>
                            </nav>
                            <div id="bodyContainer">
                                <div id="sideNav">
                                <h3>Featured characters in this issue</h3>
                                <ol>
                                    <xsl:for-each select="current()//cbml:panel/@characters ! 
                                        tokenize(., '\s+') => distinct-values()">
                                      <xsl:if test="$site-index//item[name=current()]"> 
                                          <xsl:variable name="firstApp" select="$currentFile//cbml:panel[contains(@characters, current())][1]"/>
                                          
                                          <li style="sideBarChars"><a href="characters/{current()}.html">
                                              <xsl:value-of select="current()"/></a>: First appearance 
                                          
                                          <!-- ebb: TO OUTPUT: Make use of firstApp, and construct a direct internal link to that id.
                                          This depends on how you've constructed the id below.
                                          Also, maybe the COUNT of panels in which they appear?
                                          -->
                                          </li>
                                      </xsl:if>
                                    </xsl:for-each>
                                </ol>
                                <h3>All issues</h3>
                                <ol style="toc">     
                                    <xsl:apply-templates select="$cbml-collection//titleStmt/title" mode="tocSidebar">
                                        <xsl:sort select="base-uri()! tokenize(.,'/')[last()]"/>
                                    </xsl:apply-templates>
                                    <!-- Look for our matching modal template rule for titleStmt/title
                         We'll process these to construct direct links to each file in our
                         reading view. 
                     -->  
                                </ol>
                                
 
                            </div>
                            <div id="reading-view">  
                                <xsl:apply-templates select="descendant::titleStmt/title" mode="comicTitleLine"/>
                                <xsl:apply-templates select="descendant::div"/>
                            </div>
                            </div>
                        </body>
                        
                    </html>
                    

               </xsl:result-document>
            </xsl:for-each>
       
       <xsl:for-each select="$site-index//list[@sortKey='recurring-characters']/item">
               <xsl:variable name="character" select="name"/>
               <xsl:result-document href="docs/xslt-out/characters/{$character}.html">
                   <html>
                       <head>
                           <title><xsl:value-of select="$character"/></title>
                           <link rel="stylesheet" type="text/css" href="../../style.css"/> 
                           <link rel="stylesheet" type="text/css" href="../tf2style.css"/>
                           <link rel="icon" type="image/png" href="../../materials/tflogoblue.png"/>
                       </head>
                       <body>
                           <img src="../../materials/TF2-logo.png" style="mainLogo"/>
                           <nav class = "center">
                               <a href="../../index.html">Home</a> | <a href="../toc.html">CBML Visualized</a> | <a href="../../characters.html">Characters / Stats</a> | <a href="../../code.html">Code Examples</a>
                           </nav>
                           <h1 style="characterPage"><xsl:value-of select="$character"/></h1>
                           <section style="characterMain">
                           <section class="desc">
                           <img src="../../materials/characterpics/{$character}.png" alt="Character headshot"
                           width="256" height="256" style="characterPic"/>
                               <xsl:apply-templates select="list | desc"/>
                           </section>
                               <img src="../../svg/characters/{$character}.svg" style="characterGraph"/>
                           </section>
                       </body>
                   </html>
                   
               </xsl:result-document>
           
       </xsl:for-each>
   </xsl:template> 
    
    <!-- tocPage mode -->
    <xsl:template match="titleStmt/title" mode="tocPage">
        
        <li><xsl:apply-templates select="current()"/></li>
        
    </xsl:template>
    
    <xsl:template match="titleStmt/title" mode="tocSidebar">
        
        <li><xsl:apply-templates select="current()" mode="sidebar"/></li>
        
    </xsl:template>
    
    <!-- Title line in HTML head -->
    
    <xsl:template match="titleStmt/title" mode="titleLine">
       <xsl:apply-templates/>
    </xsl:template>
    
    <xsl:template match="titleStmt/title" mode="comicTitleLine">
        <h1><xsl:apply-templates/></h1>
    </xsl:template>
    
    <xsl:template match="titleStmt/title" mode="sidebar">
        <h2><a href="{current() ! base-uri(.) ! tokenize(., '/')[last()] ! 
                substring-before(., '.xml')}.html"><xsl:apply-templates/></a></h2>
    </xsl:template>
    
    <!-- Reading view default -->
    
    
    <xsl:template match="titleStmt/title">
        <h1 style="tocTitles"><a href="{current() ! base-uri(.) ! tokenize(., '/')[last()] ! 
                substring-before(., '.xml')}.html"><xsl:apply-templates/></a></h1>
        
    </xsl:template>
    
    <xsl:template match="div[@type='page']">
        <!--ebb: PAGE BY PAGE PROCESSING -->
        <div class="flex">
            <section class="{@type}" id="page-{@n}">
                <xsl:apply-templates/>
            </section>
            <!--<section class="pageVisual">
                <!-\- ebb: Adjust this for each comic: just testing for now! -\->
                <iframe src="{@source}" title="current-page"/>
            </section>-->
        </div>
        
    </xsl:template>
    
    <xsl:template match="cbml:panel">
        <!-- ebb: Is this coded consistently in the source XML files? -->
        <div class="panel" id="page-{ancestor::div[@type='page']/@n}-panel-{@n}">
         <!-- ebb: I noticed that not all the panels have characters, so it's a good
         idea to set an <xsl:if> to process ONLY when they do. <xsl:if> is a 
         simple version of <xsl:choose>. -->
           <xsl:if test="@characters"><span class="tinyInfo">
              <xsl:text>Character(s) in this panel: </xsl:text>
              <xsl:value-of select="@characters"/>
            </span>
           </xsl:if> 
         <xsl:apply-templates/>            
            
        </div>
    
    </xsl:template>
    
    <xsl:template match="cbml:caption">
        <p class="cbml-caption">
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    
    <xsl:template match="cbml:balloon">
    <!-- ebb: Reach into the $site-index document to look up info about the speaker in
    this balloon! 
    Here we can construct tooltips and apply some CSS to them. 
    @title attribute is the leanest/simplest way, but for more styling control,
    here's w3schools tutorial:
    https://www.w3schools.com/css/css_tooltip.asp
    
    In Team Fortress code, the @who attribute matches up with the <name> element
    in the cmbl-si.xml, so that's what we're matching. You will likely need to change this
    for other projects.
    -->
        <xsl:variable name="si-match" as="element()?"
            select="$site-index//*[name ! normalize-space() ! lower-case(.) = current()/@who ! normalize-space() ! lower-case(.)]"/>
        <!-- ebb: When I created this variable and used the @as to say it's storing an element(), 
            I needed to give a zero-or-one repetition indicator: "element()?" in case there is no matching entry in the si yet! 
        The variable works just fine without this @as attribute. 
        Still, it's always best practice to "type" your variables (incidate what kind of content is expected to be in here,
        even if it's a pain sometimes. :-)
        -->
        <div class="balloon {@type}">
            <!-- ebb: What to do if a balloon isn't for speech? This is a good place
            to try <xsl:choose>. 
            -->
            <xsl:if test="@who">
                <xsl:attribute name="speaker" select="lower-case(normalize-space(@who))"/>
            </xsl:if>
            <!--lsd: adds data for the speaker for css purposes-->
          <xsl:choose> 
              <xsl:when test="@type='speech'">
              <span class="who">
                  <!-- title="{$si-match/desc}" -->
                  <!-- Above was part of span, largely unimportant currently but could be redone -->
                <xsl:value-of select="@who"/><xsl:text>: </xsl:text>
            </span>
                  <xsl:apply-templates/>
              </xsl:when>
             <!-- other types of balloons could get other xsl:when tests for processing -->
              <xsl:otherwise>
                  <xsl:if test="@type='sound'">
                      <span class="tinyInfo">
                          Sound: 
                      </span>
                  </xsl:if>
                  <!--the span below was messing up formatting for sounds, may need further editing-->
                  
                  <!--<span class="tinyInfo"><!-\-<xsl:value-of select="@type"/>-\-></span>-->
                  <xsl:if test="@type='thought'">
                      <span class="who" 
                          title="{$si-match/desc}">
                          <xsl:value-of select="@who"/><xsl:text> (thinking): </xsl:text>
                      </span>
                  </xsl:if>
                  <xsl:apply-templates/>
                  
              </xsl:otherwise>
          </xsl:choose>  
        </div>
    </xsl:template>
    
    <xsl:template match="note">
        <xsl:if test="@type='pageDesc'">
            <p class="{@type}">
                Page Description: <xsl:apply-templates/>
            </p>  
        </xsl:if>
        <xsl:if test="@type='panelDesc'">
            <p class="{@type}">
                Panel Description: <xsl:apply-templates/>
            </p>  
        </xsl:if>
        
    </xsl:template>
    
    <xsl:template match="sound">
        <span class="{name()}" style="color:red">
            <xsl:apply-templates/>
        </span>
    </xsl:template>
    
    <xsl:template match="l">
        <br><xsl:apply-templates/></br>
    </xsl:template>

    
    <!-- ebb: These are templates from another XSLT for CBML: not sure if they are
    needed / relevant to this project. Be careful where you set <p> elements in 
    HTML, though! They must not nest in valid HTML output!
    -->
    <xsl:template match="p | figDesc[not(ancestor::p)]">
        <p>
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    
    <xsl:template match="figure[not(parent::p)]">
        <figure class="{@type}">
            <xsl:apply-templates/>
            
        </figure>
  
    </xsl:template>
    
    <xsl:template match="floatingText">
        <p class="floatingText" style="{@rend}">
            Floating Text: 
                <xsl:apply-templates/>
        </p>
    </xsl:template>
    
    <xsl:template match="desc">
        <p style="white-space: pre-line">
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    
    <xsl:template match="list[parent::item]">
        <ul class="si-list">
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    
    <xsl:template match="list">
        <ul>
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    
    <xsl:template match="item">
        <li>
            <xsl:if test="@style">
                <xsl:attribute name="class" select="concat('si-', @style)"/>
            </xsl:if>
            <xsl:apply-templates/>
        </li>
    </xsl:template>

</xsl:stylesheet>