
local layout={ FrameLayout,
  layout_width = 'fill',
  layout_height = 'fill',
  id="root",
  { GLSurfaceView;
    layout_width = '350dp',
    layout_height = '350dp',
    id = "glsurface",layout_gravity="center";
  },
  { LinearLayout,
    orientation='vertical',
    layout_width='0',
    layout_height='0',
  },
  { LinearLayout,
    orientation='vertical',
    layout_width='50%w',
    layout_height='fill',
    gravity="top|left";
    {ScrollView,
      { LinearLayout,
        orientation='vertical',
        layout_width='fill',
        layout_height='fill',
        {MaterialTextView,
          id="帧率",
          textColor=primaryc,
          Typeface=jost_medium_typeface

        },
        {MaterialTextView,
          id="infotext",
          --textColor=primaryc,
          Typeface=jost_medium_typeface
        },
        {MaterialButton,
          text="debug1",
          id="debug1",
        },
        {MaterialButton,
          text="debug2",
          id="debug2",
        },
        {MaterialButton,
          text="debug3",
          id="debug3",
        },
        {MaterialTextView,
          id="debugText"}
      }
    }
  }
}

activity.setContentView(loadlayout(layout))
